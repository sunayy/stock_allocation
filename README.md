# Kotlin + Lean 4 Inventory Allocation Sample

この段階では、`kotlin/` が実行系の実装、`lean/` が仕様と証明を担います。JNI / C FFI はまだ導入せず、将来 Lean 実装を参照モデルやネイティブ連携先として差し替えやすいように、両者の関数粒度を揃えています。

## 責務分担

- Kotlin: アプリケーションで使う在庫引当ロジックを純粋関数として実装
- Lean 4: 同じロジックを参照モデルとして定義し、重要な不変条件を証明

Lean 側は証明しやすさを優先して `Nat` を使っています。Kotlin 側は `Long` を使いますが、このサンプルで意味的に対応するのは `Long` の非負領域です。Kotlin では負数の状態や操作量を `require` で拒否します。

## ディレクトリ構成

- `kotlin/`: Kotlin/JVM 実装と JUnit 5 テスト
- `lean/`: Lean 4 のモデルと証明
- `README.md`: 役割分担、対応表、実行手順

## セットアップ

### Kotlin

```bash
brew install openjdk@17
```

`kotlin/gradle.properties` で Homebrew の OpenJDK 17 を Gradle toolchain として参照します。

### Lean

```bash
brew install elan-init
elan-init -y --default-toolchain stable
```

通常のシェルでは `~/.elan/bin` を `PATH` に追加すると `lean` / `lake` を直接実行できます。

## Kotlin と Lean の対応表

| Kotlin | Lean | 説明 |
| --- | --- | --- |
| `InventoryState` | `Inventory.InventoryState` | 在庫状態 (`onHand`, `reserved`) |
| `InventoryDomain.available` | `Inventory.available` | 販売可能在庫 |
| `InventoryDomain.canAllocate` | `Inventory.canAllocate` | 引当可能判定 |
| `InventoryDomain.allocate` | `Inventory.allocate` | 引当 |
| `InventoryDomain.canRelease` | `Inventory.canRelease` | 解放可能判定 |
| `InventoryDomain.release` | `Inventory.release` | 解放 |
| `InventoryDomain.canShip` | `Inventory.canShip` | 出荷可能判定 |
| `InventoryDomain.ship` | `Inventory.ship` | 出荷 |
| `state.onHand - qty` | `Inventory.shipOnHand` | 出荷後 onHand の更新 |
| `state.reserved - qty` | `Inventory.shipReserved` | 出荷後 reserved の更新 |

## Lean の証明と Kotlin テストの対応

| Lean の定理 | 対応する Kotlin テスト | 意味 |
| --- | --- | --- |
| `available_eq_sub` | `available is onHand minus reserved` | `available = onHand - reserved` |
| `allocate_preserves_valid` | `allocate increases reserved`, `multiple valid cases preserve invariant` | 引当後も `reserved <= onHand` |
| `release_preserves_valid` | `release decreases reserved`, `multiple valid cases preserve invariant` | 解放後も `reserved <= onHand` |
| `ship_preserves_valid` | `ship decreases onHand and reserved by same quantity`, `multiple valid cases preserve invariant` | 出荷後も `reserved <= onHand` |
| `ship_reduces_both_equally` | `ship decreases onHand and reserved by same quantity` | `ship` は両方を同量だけ減らす |
| `allocate_request_not_over_available` | `can methods reflect operation validity`, `allocate fails when canAllocate is false` | 利用可能在庫を超える引当をしない |
| `release_not_over_subtract` | `release fails when canRelease is false` | 過剰解放しない |
| `ship_not_over_subtract` | `ship fails when canShip is false` | 過剰出荷しない |

## ビルドとテスト

### Kotlin

```bash
cd kotlin
./gradlew test
```

`gradlew` / `gradlew.bat` は `GRADLE_USER_HOME` が未指定のとき、プロジェクト内の `.gradle-home` を使うようにしてあります。CI や制限付き環境でもホームディレクトリへの書き込みに依存しません。

### Lean

```bash
cd lean
lake build
```

`lean-toolchain` は `stable` を参照しています。`PATH` を通していない場合は `~/.elan/bin/lake build` でも実行できます。

## 制約

- Kotlin が実装本体、Lean は仕様/証明であり、まだ実行時接続はしていない
- 1 SKU の簡略化モデルのみを対象にしている
- Kotlin の不正操作は `IllegalArgumentException` で拒否する
- Lean の関数は total に保つため、不正条件では元の状態を返す定義にしている
- DB、トランザクション、分散整合性、再試行は対象外

## 将来の拡張案

- Lean をオラクルにした差分検証
- Lean 実装を JNI / C FFI 経由で Kotlin から呼ぶ構成への移行
- property-based testing の強化
