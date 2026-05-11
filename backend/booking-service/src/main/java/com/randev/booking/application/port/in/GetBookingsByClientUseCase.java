package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingStatus;

import java.util.List;
import java.util.UUID;

/**
 * Inbound port for retrieving a client's bookings.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface GetBookingsByClientUseCase {

    /**
     * Retrieves all bookings for a client, ordered by start time descending.
     *
     * @param clientId the client identifier
     * @return list of bookings
     */
    List<Booking> getByClient(UUID clientId);

    /**
     * Retrieves bookings for a client filtered by status.
     *
     * @param clientId the client identifier
     * @param status   the booking status filter
     * @return list of bookings
     */
    List<Booking> getByClientAndStatus(UUID clientId, BookingStatus status);
}
