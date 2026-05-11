package com.randev.booking.domain.event;

import com.randev.booking.domain.model.Booking;

import java.time.Instant;
import java.util.UUID;

/**
 * Base class for all booking-related domain events.
 * Domain events represent significant business occurrences that other
 * bounded contexts may react to (e.g., notifications, analytics).
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public abstract class BookingEvent {

    private final UUID eventId;
    private final UUID bookingId;
    private final Instant occurredAt;
    private final String eventType;

    protected BookingEvent(UUID bookingId, String eventType) {
        this.eventId = UUID.randomUUID();
        this.bookingId = bookingId;
        this.occurredAt = Instant.now();
        this.eventType = eventType;
    }

    public UUID getEventId() {
        return eventId;
    }

    public UUID getBookingId() {
        return bookingId;
    }

    public Instant getOccurredAt() {
        return occurredAt;
    }

    public String getEventType() {
        return eventType;
    }

    /**
     * Creates a payload representation of the event for external publishing.
     */
    public abstract BookingEventPayload toPayload();

    /**
     * Record representing the serializable payload of a booking event.
     */
    public record BookingEventPayload(
            UUID eventId,
            UUID bookingId,
            Instant occurredAt,
            String eventType,
            UUID clientId,
            UUID storeId,
            UUID staffId,
            UUID serviceId,
            String startTime,
            String endTime,
            String status,
            String source
    ) {}
}
