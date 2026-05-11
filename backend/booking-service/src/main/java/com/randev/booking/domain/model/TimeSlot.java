package com.randev.booking.domain.model;

import java.time.LocalDateTime;
import java.util.Objects;

/**
 * Immutable value object representing a time interval with availability status.
 * Used for querying and returning available booking slots.
 *
 * @param start     the slot start time
 * @param end       the slot end time
 * @param available whether this slot is available for booking
 * @param staffId   the staff member assigned to this slot (nullable for "any staff")
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record TimeSlot(LocalDateTime start, LocalDateTime end, boolean available, java.util.UUID staffId) {

    public TimeSlot {
        Objects.requireNonNull(start, "start must not be null");
        Objects.requireNonNull(end, "end must not be null");
        if (!end.isAfter(start)) {
            throw new IllegalArgumentException("end must be after start");
        }
    }

    /**
     * Creates a time slot without a specific staff assignment.
     */
    public static TimeSlot of(LocalDateTime start, LocalDateTime end, boolean available) {
        return new TimeSlot(start, end, available, null);
    }

    /**
     * Checks if this time slot fully contains the given time range.
     *
     * @param rangeStart the range start
     * @param rangeEnd   the range end
     * @return true if this slot contains the entire range
     */
    public boolean contains(LocalDateTime rangeStart, LocalDateTime rangeEnd) {
        return !start.isAfter(rangeStart) && !end.isBefore(rangeEnd);
    }

    /**
     * Checks if this time slot overlaps with another time range.
     *
     * @param otherStart the other range start
     * @param otherEnd   the other range end
     * @return true if there is any overlap
     */
    public boolean overlaps(LocalDateTime otherStart, LocalDateTime otherEnd) {
        return start.isBefore(otherEnd) && end.isAfter(otherStart);
    }

    @Override
    public String toString() {
        return String.format("TimeSlot[%s - %s, available=%s, staffId=%s]",
                start, end, available, staffId);
    }
}
