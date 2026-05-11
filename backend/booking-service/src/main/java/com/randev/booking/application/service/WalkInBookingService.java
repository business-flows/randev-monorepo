package com.randev.booking.application.service;

import com.randev.booking.application.port.in.WalkInBookingUseCase;
import com.randev.booking.domain.event.BookingCreatedEvent;
import com.randev.booking.domain.event.BookingEventPublisher;
import com.randev.booking.domain.exception.SlotUnavailableException;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

/**
 * Service implementation for the {@link WalkInBookingUseCase}.
 * Creates instant confirmed bookings for walk-in clients at the front desk.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class WalkInBookingService implements WalkInBookingUseCase {

    private final BookingRepository bookingRepository;
    private final BookingEventPublisher eventPublisher;

    public WalkInBookingService(BookingRepository bookingRepository,
                                 BookingEventPublisher eventPublisher) {
        this.bookingRepository = bookingRepository;
        this.eventPublisher = eventPublisher;
    }

    @Override
    public Booking createWalkIn(WalkInBookingCommand command) {
        // Generate a deterministic UUID from client phone for walk-in clients
        UUID clientId = UUID.nameUUIDFromBytes(command.clientPhone().getBytes());

        boolean hasOverlap = bookingRepository.hasOverlappingBooking(
                command.staffId(), command.startTime(), command.endTime());

        if (hasOverlap) {
            throw new SlotUnavailableException(
                    command.staffId(), command.startTime(), command.endTime());
        }

        Booking booking = Booking.createWalkIn(
                clientId,
                command.storeId(),
                command.staffId(),
                command.serviceId(),
                command.startTime(),
                command.endTime(),
                command.tenantId()
        );

        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(new BookingCreatedEvent(saved));

        return saved;
    }
}
