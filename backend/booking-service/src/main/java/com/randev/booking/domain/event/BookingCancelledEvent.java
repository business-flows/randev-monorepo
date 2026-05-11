package com.randev.booking.domain.event;

import com.randev.booking.domain.model.Booking;

import java.util.UUID;

/**
 * Domain event published when a booking is cancelled.
 * Triggers cancellation notifications and calendar slot release.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class BookingCancelledEvent extends BookingEvent {

    private final Booking booking;
    private final String reason;

    public BookingCancelledEvent(Booking booking, String reason) {
        super(booking.getId(), "BOOKING_CANCELLED");
        this.booking = booking;
        this.reason = reason;
    }

    public Booking getBooking() {
        return booking;
    }

    public String getReason() {
        return reason;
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
