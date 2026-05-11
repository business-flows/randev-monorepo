package com.randev.booking.application.service;

import com.randev.booking.application.port.in.RescheduleBookingUseCase;
import com.randev.booking.domain.event.BookingEventPublisher;
import com.randev.booking.domain.event.BookingRescheduledEvent;
import com.randev.booking.domain.exception.BookingNotFoundException;
import com.randev.booking.domain.exception.SlotUnavailableException;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Service implementation for the {@link RescheduleBookingUseCase}.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class RescheduleBookingService implements RescheduleBookingUseCase {

    private final BookingRepository bookingRepository;
    private final BookingEventPublisher eventPublisher;

    public RescheduleBookingService(BookingRepository bookingRepository,
                                     BookingEventPublisher eventPublisher) {
        this.bookingRepository = bookingRepository;
        this.eventPublisher = eventPublisher;
    }

    @Override
    public Booking reschedule(RescheduleBookingCommand command) {
        Booking booking = bookingRepository.findById(command.bookingId())
                .orElseThrow(() -> new BookingNotFoundException(command.bookingId()));

        var overlaps = bookingRepository.findOverlapping(
                booking.getStaffId(), command.newStartTime(), command.newEndTime(), command.bookingId());

        if (!overlaps.isEmpty()) {
            throw new SlotUnavailableException(
                    booking.getStaffId(), command.newStartTime(), command.newEndTime());
        }

        var oldStart = booking.getStartTime();
        var oldEnd = booking.getEndTime();

        booking.reschedule(command.newStartTime(), command.newEndTime());

        Booking saved = bookingRepository.save(booking);
        eventPublisher.publish(new BookingRescheduledEvent(saved, oldStart, oldEnd));

        return saved;
    }
}
