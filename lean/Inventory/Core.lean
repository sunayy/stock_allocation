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

theorem available_eq_sub (s : InventoryState) :
    available s = s.onHand - s.reserved := rfl

theorem canAllocate_qty_le_available {s : InventoryState} {qty : Nat}
    (hCan : canAllocate s qty = true) :
    qty <= available s := by
  simpa [canAllocate] using hCan

theorem canRelease_qty_le_reserved {s : InventoryState} {qty : Nat}
    (hCan : canRelease s qty = true) :
    qty <= s.reserved := by
  simpa [canRelease] using hCan

theorem canShip_qty_le_reserved {s : InventoryState} {qty : Nat}
    (hCan : canShip s qty = true) :
    qty <= s.reserved := by
  simpa [canShip] using hCan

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

theorem release_preserves_valid {s : InventoryState} {qty : Nat}
    (hValid : valid s)
    (hCan : canRelease s qty = true) :
    valid (release s qty) := by
  have hQty : qty <= s.reserved := canRelease_qty_le_reserved hCan
  simp [release, hCan, valid]
  exact le_trans (Nat.sub_le _ _) hValid

theorem ship_preserves_valid {s : InventoryState} {qty : Nat}
    (hValid : valid s)
    (hCan : canShip s qty = true) :
    valid (ship s qty) := by
  have hQty : qty <= s.reserved := canShip_qty_le_reserved hCan
  simp [ship, hCan, valid, shipOnHand, shipReserved]
  exact Nat.sub_le_sub_right hValid qty

theorem ship_reduces_both_equally {s : InventoryState} {qty : Nat}
    (hCan : canShip s qty = true) :
    (ship s qty).onHand = s.onHand - qty ∧ (ship s qty).reserved = s.reserved - qty := by
  simp [ship, hCan, shipOnHand, shipReserved]

theorem allocate_request_not_over_available {s : InventoryState} {qty : Nat}
    (hCan : canAllocate s qty = true) :
    qty <= available s := by
  exact canAllocate_qty_le_available hCan

theorem release_not_over_subtract {s : InventoryState} {qty : Nat}
    (hCan : canRelease s qty = true) :
    qty <= s.reserved := by
  exact canRelease_qty_le_reserved hCan

theorem ship_not_over_subtract {s : InventoryState} {qty : Nat}
    (hCan : canShip s qty = true) :
    qty <= s.reserved := by
  exact canShip_qty_le_reserved hCan

end Inventory
