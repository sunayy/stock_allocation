package com.example.inventory

import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class InventoryDomainTest {
    @Test
    fun `available is onHand minus reserved`() {
        val state = InventoryState(onHand = 10, reserved = 4)

        assertEquals(6, InventoryDomain.available(state))
    }

    @Test
    fun `allocate increases reserved`() {
        val state = InventoryState(onHand = 10, reserved = 3)

        val next = InventoryDomain.allocate(state, requested = 4)

        assertEquals(10, next.onHand)
        assertEquals(7, next.reserved)
        assertInvariant(next)
    }

    @Test
    fun `release decreases reserved`() {
        val state = InventoryState(onHand = 10, reserved = 6)

        val next = InventoryDomain.release(state, qty = 4)

        assertEquals(10, next.onHand)
        assertEquals(2, next.reserved)
        assertInvariant(next)
    }

    @Test
    fun `ship decreases onHand and reserved by same quantity`() {
        val state = InventoryState(onHand = 10, reserved = 6)

        val next = InventoryDomain.ship(state, qty = 4)

        assertEquals(6, next.onHand)
        assertEquals(2, next.reserved)
        assertEquals(state.onHand - 4, next.onHand)
        assertEquals(state.reserved - 4, next.reserved)
        assertInvariant(next)
    }

    @Test
    fun `allocate fails when canAllocate is false`() {
        val state = InventoryState(onHand = 10, reserved = 8)

        assertFalse(InventoryDomain.canAllocate(state, requested = 3))
        assertFailsWith<IllegalArgumentException> {
            InventoryDomain.allocate(state, requested = 3)
        }
    }

    @Test
    fun `release fails when canRelease is false`() {
        val state = InventoryState(onHand = 10, reserved = 2)

        assertFalse(InventoryDomain.canRelease(state, qty = 3))
        assertFailsWith<IllegalArgumentException> {
            InventoryDomain.release(state, qty = 3)
        }
    }

    @Test
    fun `ship fails when canShip is false`() {
        val state = InventoryState(onHand = 10, reserved = 2)

        assertFalse(InventoryDomain.canShip(state, qty = 3))
        assertFailsWith<IllegalArgumentException> {
            InventoryDomain.ship(state, qty = 3)
        }
    }

    @Test
    fun `negative quantities are rejected`() {
        val state = InventoryState(onHand = 10, reserved = 2)

        assertFalse(InventoryDomain.canAllocate(state, requested = -1))
        assertFalse(InventoryDomain.canRelease(state, qty = -1))
        assertFalse(InventoryDomain.canShip(state, qty = -1))

        assertFailsWith<IllegalArgumentException> { InventoryDomain.allocate(state, -1) }
        assertFailsWith<IllegalArgumentException> { InventoryDomain.release(state, -1) }
        assertFailsWith<IllegalArgumentException> { InventoryDomain.ship(state, -1) }
    }

    @Test
    fun `multiple valid cases preserve invariant`() {
        val states = listOf(
            InventoryState(onHand = 0, reserved = 0),
            InventoryState(onHand = 1, reserved = 0),
            InventoryState(onHand = 5, reserved = 2),
            InventoryState(onHand = 10, reserved = 10),
            InventoryState(onHand = 100, reserved = 40)
        )

        for (state in states) {
            for (qty in 0L..state.onHand) {
                if (InventoryDomain.canAllocate(state, qty)) {
                    val next = InventoryDomain.allocate(state, qty)
                    assertInvariant(next)
                    assertEquals(
                        InventoryDomain.available(state) - qty,
                        InventoryDomain.available(next)
                    )
                }
                if (InventoryDomain.canRelease(state, qty)) {
                    val next = InventoryDomain.release(state, qty)
                    assertInvariant(next)
                }
                if (InventoryDomain.canShip(state, qty)) {
                    val next = InventoryDomain.ship(state, qty)
                    assertInvariant(next)
                    assertEquals(state.onHand - qty, next.onHand)
                    assertEquals(state.reserved - qty, next.reserved)
                }
            }
        }
    }

    @Test
    fun `can methods reflect operation validity`() {
        val state = InventoryState(onHand = 8, reserved = 3)

        assertTrue(InventoryDomain.canAllocate(state, 5))
        assertFalse(InventoryDomain.canAllocate(state, 6))
        assertTrue(InventoryDomain.canRelease(state, 3))
        assertFalse(InventoryDomain.canRelease(state, 4))
        assertTrue(InventoryDomain.canShip(state, 3))
        assertFalse(InventoryDomain.canShip(state, 4))
    }

    private fun assertInvariant(state: InventoryState) {
        assertTrue(state.reserved <= state.onHand, "reserved <= onHand should hold for $state")
        assertTrue(state.onHand >= 0, "onHand should be non-negative for $state")
        assertTrue(state.reserved >= 0, "reserved should be non-negative for $state")
    }
}
