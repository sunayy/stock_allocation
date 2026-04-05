package com.example.inventory

data class InventoryState(
    val onHand: Long,
    val reserved: Long
) {
    init {
        require(onHand >= 0) { "onHand must be non-negative: $onHand" }
        require(reserved >= 0) { "reserved must be non-negative: $reserved" }
        require(reserved <= onHand) {
            "reserved must be less than or equal to onHand: reserved=$reserved, onHand=$onHand"
        }
    }
}
