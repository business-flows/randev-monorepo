package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;

import java.time.LocalDateTime;
import java.util.UUID;

/**
 * Inbound port for walk-in bookings created directly by staff at the front desk.
 * Provides instant booking with client autocomplete from history.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface WalkInBookingUseCase {

    /**
     * Creates an instant walk-in booking, bypassing normal confirmation flow.
     * The booking is immediately CONFIRMED.
     *
     * @param command the walk-in booking command
     * @return the confirmed booking
     */
    Booking createWalkIn(WalkInBookingCommand command);

    /**
     * Command object for walk-in booking.
     */
    record WalkInBookingCommand(
            String clientName,
            String clientPhone,
            String clientEmail,
            UUID storeId,
            UUID staffId,
            UUID serviceId,
            LocalDateTime startTime,
            LocalDateTime endTime,
            UUID tenantId
    ) {}
}
