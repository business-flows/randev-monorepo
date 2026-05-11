package com.randev.booking.application.service;

import com.randev.booking.application.port.in.GetBookingsByStaffUseCase;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

/**
 * Service implementation for the {@link GetBookingsByStaffUseCase}.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional(readOnly = true)
public class GetBookingsByStaffService implements GetBookingsByStaffUseCase {

    private final BookingRepository bookingRepository;

    public GetBookingsByStaffService(BookingRepository bookingRepository) {
        this.bookingRepository = bookingRepository;
    }

    @Override
    public List<Booking> getByStaffAndDate(UUID staffId, LocalDate date) {
        return getByStaffAndDateRange(staffId, date, date);
    }

    @Override
    public List<Booking> getByStaffAndDateRange(UUID staffId, LocalDate from, LocalDate to) {
        return bookingRepository.findByStaffAndTimeRange(
                staffId, from.atStartOfDay(), to.atTime(LocalTime.MAX));
    }
}
