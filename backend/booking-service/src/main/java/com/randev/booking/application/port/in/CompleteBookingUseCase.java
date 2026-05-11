package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;

import java.util.UUID;

/**
 * Inbound port for marking a booking as completed.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface CompleteBookingUseCase {

    /**
     * Marks a confirmed booking as completed.
     *
     * @param command the complete command
     * @return the completed booking
     */
    Booking complete(CompleteBookingCommand command);

    /**
     * Command object for completing a booking.
     */
    record CompleteBookingCommand(
            UUID bookingId,
            UUID completedByStaffId,
            String completionNotes
    ) {}
}
