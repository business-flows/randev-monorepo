package com.randev.booking.unit.domain;

import com.randev.booking.domain.model.TimeSlot;

import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;

import static org.assertj.core.api.Assertions.*;

/**
 * Unit tests for the TimeSlot value object.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
class TimeSlotTest {

    @Test
    void shouldCreateValidTimeSlot() {
        LocalDateTime start = LocalDateTime.of(2025, 6, 1, 10, 0);
        LocalDateTime end = LocalDateTime.of(2025, 6, 1, 10, 30);

        TimeSlot slot = TimeSlot.of(start, end, true);

        assertThat(slot.start()).isEqualTo(start);
        assertThat(slot.end()).isEqualTo(end);
        assertThat(slot.available()).isTrue();
        assertThat(slot.staffId()).isNull();
    }

    @Test
    void shouldDetectOverlap() {
        LocalDateTime start = LocalDateTime.of(2025, 6, 1, 10, 0);
        LocalDateTime end = LocalDateTime.of(2025, 6, 1, 11, 0);

        TimeSlot slot = TimeSlot.of(start, end, true);

        assertThat(slot.overlaps(
                LocalDateTime.of(2025, 6, 1, 10, 30),
                LocalDateTime.of(2025, 6, 1, 10, 45)
        )).isTrue();

        assertThat(slot.overlaps(
                LocalDateTime.of(2025, 6, 1, 9, 0),
                LocalDateTime.of(2025, 6, 1, 10, 0)
        )).isFalse();
    }

    @Test
    void shouldContainSubRange() {
        LocalDateTime start = LocalDateTime.of(2025, 6, 1, 9, 0);
        LocalDateTime end = LocalDateTime.of(2025, 6, 1, 17, 0);

        TimeSlot slot = TimeSlot.of(start, end, true);

        assertThat(slot.contains(
                LocalDateTime.of(2025, 6, 1, 10, 0),
                LocalDateTime.of(2025, 6, 1, 11, 0)
        )).isTrue();

        assertThat(slot.contains(
                LocalDateTime.of(2025, 6, 1, 8, 0),
                LocalDateTime.of(2025, 6, 1, 10, 0)
        )).isFalse();
    }

    @Test
    void shouldRejectInvalidTimeRange() {
        LocalDateTime start = LocalDateTime.of(2025, 6, 1, 10, 0);
        LocalDateTime end = LocalDateTime.of(2025, 6, 1, 9, 0);

        assertThatThrownBy(() -> TimeSlot.of(start, end, true))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("end must be after start");
    }
}
