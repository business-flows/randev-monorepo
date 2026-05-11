package com.randev.booking.domain.event;

import com.randev.booking.domain.model.Booking;

import java.time.LocalDateTime;

/**
 * Domain event published when a booking is rescheduled to a new time slot.
 * Triggers update notifications to client and staff.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class BookingRescheduledEvent extends BookingEvent {

    private final Booking booking;
    private final LocalDateTime previousStartTime;
    private final LocalDateTime previousEndTime;

    public BookingRescheduledEvent(Booking booking,
                                    LocalDateTime previousStartTime,
                                    LocalDateTime previousEndTime) {
        super(booking.getId(), "BOOKING_RESCHEDULED");
        this.booking = booking;
        this.previousStartTime = previousStartTime;
        this.previousEndTime = previousEndTime;
    }

    public Booking getBooking() {
        return booking;
    }

    public LocalDateTime getPreviousStartTime() {
        return previousStartTime;
    }

    public LocalDateTime getPreviousEndTime() {
        return previousEndTime;
    }

    @Override
    public BookingEventPayload toPayload() {
        return new BookingEventPayload(
                getEventId(),
                booking.getId(),
                getOccurredAt(),
                getEventType(),
                booking.getClientId(),
                booking.getStoreId(),
                booking.getStaffId(),
                booking.getServiceId(),
                booking.getStartTime().toString(),
                booking.getEndTime().toString(),
                booking.getStatus().name(),
                booking.getSource().name()
        );
    }
}
