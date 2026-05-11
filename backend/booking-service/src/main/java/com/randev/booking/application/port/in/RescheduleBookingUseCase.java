package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Inbound port for rescheduling a booking to a new time slot.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface RescheduleBookingUseCase {

    /**
     * Reschedules an existing booking to a new time slot.
     *
     * @param command the reschedule command
     * @return the rescheduled booking
     */
    Booking reschedule(RescheduleBookingCommand command);

    /**
     * Command object for rescheduling a booking.
     */
    record RescheduleBookingCommand(
            UUID bookingId,
            UUID requestedByUserId,
            LocalDateTime newStartTime,
            LocalDateTime newEndTime
    ) {}
}
