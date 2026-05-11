package com.randev.booking.application.service;

import com.randev.booking.application.port.in.GetBookingsByClientUseCase;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingStatus;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

/**
 * Service implementation for the {@link GetBookingsByClientUseCase}.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional(readOnly = true)
public class GetBookingsByClientService implements GetBookingsByClientUseCase {

    private final BookingRepository bookingRepository;

    public GetBookingsByClientService(BookingRepository bookingRepository) {
        this.bookingRepository = bookingRepository;
    }

    @Override
    public List<Booking> getByClient(UUID clientId) {
        return bookingRepository.findByClientId(clientId);
    }

    @Override
    public List<Booking> getByClientAndStatus(UUID clientId, BookingStatus status) {
        return bookingRepository.findByClientId(clientId).stream()
                .filter(b -> b.getStatus() == status)
                .toList();
    }
}
