package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingSource;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Inbound port for creating a new booking.
 * Validates availability and persists the booking.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface CreateBookingUseCase {

    /**
     * Creates a new booking after validating slot availability.
     *
     * @param command the create booking command
     * @return the created booking
     * @throws com.randev.booking.domain.exception.SlotUnavailableException if slot is taken
     */
    Booking create(CreateBookingCommand command);

    /**
     * Command object for creating a booking.
     */
    record CreateBookingCommand(
            UUID clientId,
            UUID storeId,
            UUID staffId,
            UUID serviceId,
            LocalDateTime startTime,
            LocalDateTime endTime,
            BookingSource source,
            String clientNotes,
            UUID tenantId
    ) {}
}
