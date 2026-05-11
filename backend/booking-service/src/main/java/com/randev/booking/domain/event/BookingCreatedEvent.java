package com.randev.booking.domain.event;

import com.randev.booking.domain.model.Booking;

import java.util.UUID;

/**
 * Domain event published when a new booking is created.
 * Triggers notification workflows and calendar updates.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class BookingCreatedEvent extends BookingEvent {

    private final Booking booking;

    public BookingCreatedEvent(Booking booking) {
        super(booking.getId(), "BOOKING_CREATED");
        this.booking = booking;
    }

    public Booking getBooking() {
        return booking;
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
