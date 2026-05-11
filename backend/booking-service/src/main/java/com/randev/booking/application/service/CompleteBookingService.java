package com.randev.booking.application.service;

import com.randev.booking.application.port.in.CompleteBookingUseCase;
import com.randev.booking.domain.event.BookingCompletedEvent;
import com.randev.booking.domain.event.BookingEventPublisher;
import com.randev.booking.domain.exception.BookingNotFoundException;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Service implementation for the {@link CompleteBookingUseCase}.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class CompleteBookingService implements CompleteBookingUseCase {

    private final BookingRepository bookingRepository;
    private final BookingEventPublisher eventPublisher;

    public CompleteBookingService(BookingRepository bookingRepository,
                                   BookingEventPublisher eventPublisher) {
        this.bookingRepository = bookingRepository;
        this.eventPublisher = eventPublisher;
    }

    @Override
    public Booking complete(CompleteBookingCommand command) {
        Booking booking = bookingRepository.findById(command.bookingId())
                .orElseThrow(() -> new BookingNotFoundException(command.bookingId()));

        if (command.completionNotes() != null) {
            booking.setStaffNotes(command.completionNotes());
        }

        booking.complete();

        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(new BookingCompletedEvent(saved));

        return saved;
    }
}
