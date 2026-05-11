package com.randev.booking.domain.exception;

import java.util.UUID;

/**
 * Exception thrown when a requested booking cannot be found.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class BookingNotFoundException extends DomainException {

    public BookingNotFoundException(UUID bookingId) {
        super("Booking not found with id: " + bookingId, "BOOKING_NOT_FOUND");
    }
}
