package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * Inbound port for retrieving bookings by store (calendar view).
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface GetBookingsByStoreUseCase {

    /**
     * Retrieves all bookings for a store on a specific date.
     *
     * @param storeId the store identifier
     * @param date    the date to query
     * @return list of bookings
     */
    List<Booking> getByStoreAndDate(UUID storeId, LocalDate date);

    /**
     * Retrieves all bookings for a store within a date range.
     *
     * @param storeId the store identifier
     * @param from    start date (inclusive)
     * @param to      end date (inclusive)
     * @return list of bookings
     */
    List<Booking> getByStoreAndDateRange(UUID storeId, LocalDate from, LocalDate to);
}
