package com.randev.booking.application.service;

import com.randev.booking.application.port.in.GetBookingsByStoreUseCase;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * Service implementation for the {@link GetBookingsByStoreUseCase}.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional(readOnly = true)
public class GetBookingsByStoreService implements GetBookingsByStoreUseCase {

    private final BookingRepository bookingRepository;

    public GetBookingsByStoreService(BookingRepository bookingRepository) {
        this.bookingRepository = bookingRepository;
    }

    @Override
    public List<Booking> getByStoreAndDate(UUID storeId, LocalDate date) {
        return getByStoreAndDateRange(storeId, date, date);
    }

    @Override
    public List<Booking> getByStoreAndDateRange(UUID storeId, LocalDate from, LocalDate to) {
        return bookingRepository.findByStoreAndTimeRange(
                storeId, from.atStartOfDay(), to.atTime(java.time.LocalTime.MAX));
    }
}
