package com.randev.booking.domain.event;

import com.randev.booking.domain.model.Booking;

/**
 * Domain event published when a booking is marked as completed.
 * Triggers review requests, analytics updates, and staff performance tracking.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class BookingCompletedEvent extends BookingEvent {

    private final Booking booking;

    public BookingCompletedEvent(Booking booking) {
        super(booking.getId(), "BOOKING_COMPLETED");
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
