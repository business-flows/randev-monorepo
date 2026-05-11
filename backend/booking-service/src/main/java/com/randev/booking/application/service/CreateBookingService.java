package com.randev.booking.application.service;

import com.randev.booking.application.port.in.CreateBookingUseCase;
import com.randev.booking.application.port.out.AvailabilityServicePort;
import com.randev.booking.domain.event.BookingCreatedEvent;
import com.randev.booking.domain.event.BookingEventPublisher;
import com.randev.booking.domain.exception.SlotUnavailableException;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import java.time.LocalDateTime;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Service implementation for the {@link CreateBookingUseCase}.
 * Validates slot availability before creating and persisting a booking.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class CreateBookingService implements CreateBookingUseCase {

    private final BookingRepository bookingRepository;
    private final BookingEventPublisher eventPublisher;

    public CreateBookingService(BookingRepository bookingRepository,
                                 BookingEventPublisher eventPublisher) {
        this.bookingRepository = bookingRepository;
        this.eventPublisher = eventPublisher;
    }

    @Override
    public Booking create(CreateBookingCommand command) {
        // Check for overlapping bookings on the same staff
        boolean hasOverlap = bookingRepository.hasOverlappingBooking(
                command.staffId(), command.startTime(), command.endTime());

        if (hasOverlap) {
            throw new SlotUnavailableException(
                    command.staffId(), command.startTime(), command.endTime());
        }

        Booking booking = Booking.create(
                command.clientId(),
                command.storeId(),
                command.staffId(),
                command.serviceId(),
                command.startTime(),
                command.endTime(),
                command.source(),
                command.tenantId()
        );

        if (command.clientNotes() != null) {
            booking.setClientNotes(command.clientNotes());
        }

        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(new BookingCreatedEvent(saved));

        return saved;
    }
}
