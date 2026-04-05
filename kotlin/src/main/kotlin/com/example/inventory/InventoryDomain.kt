package com.example.inventory

object InventoryDomain {
    fun available(state: InventoryState): Long = state.onHand - state.reserved

    fun canAllocate(state: InventoryState, requested: Long): Boolean =
        requested >= 0 && requested <= available(state)

    fun allocate(state: InventoryState, requested: Long): InventoryState {
        require(canAllocate(state, requested)) {
            "Cannot allocate requested=$requested for state=$state"
        }
        return state.copy(reserved = state.reserved + requested)
    }

    fun canRelease(state: InventoryState, qty: Long): Boolean =
        qty >= 0 && qty <= state.reserved

    fun release(state: InventoryState, qty: Long): InventoryState {
        require(canRelease(state, qty)) {
            "Cannot release qty=$qty for state=$state"
        }
        return state.copy(reserved = state.reserved - qty)
    }

    fun canShip(state: InventoryState, qty: Long): Boolean =
        qty >= 0 && qty <= state.reserved

    fun ship(state: InventoryState, qty: Long): InventoryState {
        require(canShip(state, qty)) {
            "Cannot ship qty=$qty for state=$state"
        }
        return InventoryState(
            onHand = state.onHand - qty,
            reserved = state.reserved - qty
        )
    }
}
