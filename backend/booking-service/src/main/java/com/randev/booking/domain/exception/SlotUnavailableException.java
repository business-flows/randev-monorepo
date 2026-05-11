package com.randev.booking.domain.exception;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Exception thrown when the requested time slot is not available for booking.
 * May occur due to conflicting bookings, staff breaks, or business hours constraints.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class SlotUnavailableException extends DomainException {

    public SlotUnavailableException(UUID staffId, LocalDateTime startTime, LocalDateTime endTime) {
        super(String.format("Time slot %s - %s is not available for staff %s",
                startTime, endTime, staffId), "SLOT_UNAVAILABLE");
    }

    public SlotUnavailableException(String message) {
        super(message, "SLOT_UNAVAILABLE");
    }
}
