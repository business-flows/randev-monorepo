package com.randev.booking.domain.model;

/**
 * Represents the lifecycle status of a booking within the system.
 *
 * <p>Valid transitions:</p>
 * <ul>
 *   <li>PENDING → CONFIRMED, CANCELLED</li>
 *   <li>CONFIRMED → COMPLETED, CANCELLED, NO_SHOW</li>
 *   <li>COMPLETED → (terminal)</li>
 *   <li>CANCELLED → (terminal)</li>
 *   <li>NO_SHOW → (terminal)</li>
 * </ul>
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public enum BookingStatus {
    /** Booking created, awaiting confirmation */
    PENDING,
    /** Booking confirmed, scheduled on calendar */
    CONFIRMED,
    /** Appointment completed successfully */
    COMPLETED,
    /** Booking cancelled by client or staff */
    CANCELLED,
    /** Client did not show up for confirmed appointment */
    NO_SHOW
}
