package com.randev.booking.application.service;

import com.randev.booking.application.port.in.CancelBookingUseCase;
import com.randev.booking.domain.event.BookingCancelledEvent;
import com.randev.booking.domain.event.BookingEventPublisher;
import com.randev.booking.domain.exception.BookingNotFoundException;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Service implementation for the {@link CancelBookingUseCase}.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class CancelBookingService implements CancelBookingUseCase {

    private final BookingRepository bookingRepository;
    private final BookingEventPublisher eventPublisher;

    public CancelBookingService(BookingRepository bookingRepository,
                                 BookingEventPublisher eventPublisher) {
        this.bookingRepository = bookingRepository;
        this.eventPublisher = eventPublisher;
    }

    @Override
    public Booking cancel(CancelBookingCommand command) {
        Booking booking = bookingRepository.findById(command.bookingId())
                .orElseThrow(() -> new BookingNotFoundException(command.bookingId()));

        booking.cancel(command.cancellationWindowMinutes());

        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(new BookingCancelledEvent(saved, command.reason()));

        return saved;
    }
}
