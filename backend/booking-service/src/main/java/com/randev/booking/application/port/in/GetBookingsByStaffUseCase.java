package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * Inbound port for retrieving a staff member's bookings.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface GetBookingsByStaffUseCase {

    /**
     * Retrieves bookings for a staff member on a specific date.
     *
     * @param staffId the staff identifier
     * @param date    the date to query
     * @return list of bookings
     */
    List<Booking> getByStaffAndDate(UUID staffId, LocalDate date);

    /**
     * Retrieves bookings for a staff member within a date range.
     *
     * @param staffId the staff identifier
     * @param from    start date (inclusive)
     * @param to      end date (inclusive)
     * @return list of bookings
     */
    List<Booking> getByStaffAndDateRange(UUID staffId, LocalDate from, LocalDate to);
}
