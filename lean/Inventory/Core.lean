namespace Inventory

structure InventoryState where
  onHand : Nat
  reserved : Nat
deriving Repr, DecidableEq

def valid (s : InventoryState) : Prop :=
  s.reserved <= s.onHand

def available (s : InventoryState) : Nat :=
  s.onHand - s.reserved

def canAllocate (s : InventoryState) (qty : Nat) : Bool :=
  qty <= available s

def allocate (s : InventoryState) (qty : Nat) : InventoryState :=
  if canAllocate s qty then
    { s with reserved := s.reserved + qty }
  else
    s

def canRelease (s : InventoryState) (qty : Nat) : Bool :=
  qty <= s.reserved

def release (s : InventoryState) (qty : Nat) : InventoryState :=
  if canRelease s qty then
    { s with reserved := s.reserved - qty }
  else
    s

def canShip (s : InventoryState) (qty : Nat) : Bool :=
  qty <= s.reserved

def shipOnHand (s : InventoryState) (qty : Nat) : Nat :=
  s.onHand - qty

def shipReserved (s : InventoryState) (qty : Nat) : Nat :=
  s.reserved - qty

def ship (s : InventoryState) (qty : Nat) : InventoryState :=
  if canShip s qty then
    { onHand := shipOnHand s qty, reserved := shipReserved s qty }
  else
    s

-- `available` は `Nat` 上の減算としてそのまま定義している。
-- したがって、この定理は定義を展開しただけの形になる。
theorem available_eq_sub (s : InventoryState) :
    available s = s.onHand - s.reserved := rfl

-- `canAllocate = true` は `qty <= available s` を Bool で表したものに対応する。
theorem canAllocate_qty_le_available {s : InventoryState} {qty : Nat}
    (hCan : canAllocate s qty = true) :
    qty <= available s := by
  simpa [canAllocate] using hCan

-- `canRelease = true` は `qty <= reserved` を Bool で表したものに対応する。
theorem canRelease_qty_le_reserved {s : InventoryState} {qty : Nat}
    (hCan : canRelease s qty = true) :
    qty <= s.reserved := by
  simpa [canRelease] using hCan

-- `canShip = true` も release と同じで、`reserved` を超えないことを表す。
theorem canShip_qty_le_reserved {s : InventoryState} {qty : Nat}
    (hCan : canShip s qty = true) :
    qty <= s.reserved := by
  simpa [canShip] using hCan

-- allocate が許可されているなら `qty <= available` が成り立つ。
-- 両辺に `reserved` を足すと
--   reserved + qty <= reserved + available
-- となり、さらに不変条件 `reserved <= onHand` から
--   reserved + available = onHand
-- が従うので、allocate 後も `reserved <= onHand` を保てる。
theorem allocate_preserves_valid {s : InventoryState} {qty : Nat}
    (hValid : valid s)
    (hCan : canAllocate s qty = true) :
    valid (allocate s qty) := by
  have hQty : qty <= available s := canAllocate_qty_le_available hCan
  have hEq : s.reserved + available s = s.onHand := by
    simpa [available] using Nat.add_sub_of_le hValid
  simp [allocate, hCan, valid]
  calc
    s.reserved + qty <= s.reserved + available s := Nat.add_le_add_left hQty s.reserved
    _ = s.onHand := hEq

-- release では `reserved` が減るだけなので、新しい reserved は元の reserved 以下になる。
-- もともと `reserved <= onHand` が成り立っているため、不変条件はそのまま維持される。
theorem release_preserves_valid {s : InventoryState} {qty : Nat}
    (hValid : valid s)
    (hCan : canRelease s qty = true) :
    valid (release s qty) := by
  have hQty : qty <= s.reserved := canRelease_qty_le_reserved hCan
  have hPreserved : s.reserved - qty <= s.onHand := by
    exact Nat.le_trans (Nat.sub_le _ _) hValid
  simpa [release, hCan, valid] using hPreserved

-- ship では `reserved` と `onHand` の両方から同じ数量を引く。
-- `reserved <= onHand` の両辺から同じ値を引いても順序は保たれるため、
-- ship 後も不変条件は維持される。
theorem ship_preserves_valid {s : InventoryState} {qty : Nat}
    (hValid : valid s)
    (hCan : canShip s qty = true) :
    valid (ship s qty) := by
  have hQty : qty <= s.reserved := canShip_qty_le_reserved hCan
  simp [ship, hCan, valid, shipOnHand, shipReserved]
  simpa using Nat.sub_le_sub_right hValid qty

-- ship が許可されている場合、`ship` の定義は helper 関数
-- `shipOnHand` と `shipReserved` をそのまま使うレコードに簡約される。
theorem ship_reduces_both_equally {s : InventoryState} {qty : Nat}
    (hCan : canShip s qty = true) :
    (ship s qty).onHand = s.onHand - qty ∧ (ship s qty).reserved = s.reserved - qty := by
  simp [ship, hCan, shipOnHand, shipReserved]

-- allocate のガード条件を、命題として言い直しただけの定理。
theorem allocate_request_not_over_available {s : InventoryState} {qty : Nat}
    (hCan : canAllocate s qty = true) :
    qty <= available s := by
  exact canAllocate_qty_le_available hCan

-- release が成功したなら、差し引いた数量は元の reserved 以下である。
theorem release_not_over_subtract {s : InventoryState} {qty : Nat}
    (hCan : canRelease s qty = true) :
    qty <= s.reserved := by
  exact canRelease_qty_le_reserved hCan

-- ship が成功したなら、差し引いた数量は元の reserved 以下である。
theorem ship_not_over_subtract {s : InventoryState} {qty : Nat}
    (hCan : canShip s qty = true) :
    qty <= s.reserved := by
  exact canShip_qty_le_reserved hCan

end Inventory
