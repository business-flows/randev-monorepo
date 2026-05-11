package com.randev.booking.unit.domain;

import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingSource;
import com.randev.booking.domain.model.BookingStatus;

import org.junit.jupiter.api.Test;

import java.time.LocalDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;

/**
 * Unit tests for the Booking domain aggregate.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
class BookingTest {

    private static final UUID CLIENT_ID = UUID.randomUUID();
    private static final UUID STORE_ID = UUID.randomUUID();
    private static final UUID STAFF_ID = UUID.randomUUID();
    private static final UUID SERVICE_ID = UUID.randomUUID();
    private static final UUID TENANT_ID = UUID.randomUUID();

    @Test
    void shouldCreateBookingWithPendingStatus() {
        LocalDateTime start = LocalDateTime.now().plusDays(1);
        LocalDateTime end = start.plusMinutes(30);

        Booking booking = Booking.create(CLIENT_ID, STORE_ID, STAFF_ID, SERVICE_ID,
                start, end, BookingSource.APP, TENANT_ID);

        assertThat(booking).isNotNull();
        assertThat(booking.getId()).isNotNull();
        assertThat(booking.getStatus()).isEqualTo(BookingStatus.PENDING);
        assertThat(booking.getClientId()).isEqualTo(CLIENT_ID);
        assertThat(booking.getStoreId()).isEqualTo(STORE_ID);
        assertThat(booking.getStaffId()).isEqualTo(STAFF_ID);
        assertThat(booking.getServiceId()).isEqualTo(SERVICE_ID);
        assertThat(booking.getSource()).isEqualTo(BookingSource.APP);
    }

    @Test
    void shouldConfirmPendingBooking() {
        Booking booking = createPendingBooking();

        booking.confirm();

        assertThat(booking.getStatus()).isEqualTo(BookingStatus.CONFIRMED);
    }

    @Test
    void shouldCancelConfirmedBookingWithinWindow() {
        Booking booking = createConfirmedBooking();
        long window = 1440; // 24 hours

        booking.cancel(window);

        assertThat(booking.getStatus()).isEqualTo(BookingStatus.CANCELLED);
    }

    @Test
    void shouldNotCancelCompletedBooking() {
        Booking booking = createCompletedBooking();

        assertThatThrownBy(() -> booking.cancel(1440))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Cannot cancel");
    }

    @Test
    void shouldRescheduleConfirmedBooking() {
        Booking booking = createConfirmedBooking();
        LocalDateTime newStart = LocalDateTime.now().plusDays(2);
        LocalDateTime newEnd = newStart.plusMinutes(30);

        booking.reschedule(newStart, newEnd);

        assertThat(booking.getStartTime()).isEqualTo(newStart);
        assertThat(booking.getEndTime()).isEqualTo(newEnd);
        assertThat(booking.getStatus()).isEqualTo(BookingStatus.CONFIRMED);
    }

    @Test
    void shouldCompleteConfirmedBooking() {
        Booking booking = createConfirmedBooking();

        booking.complete();

        assertThat(booking.getStatus()).isEqualTo(BookingStatus.COMPLETED);
    }

    @Test
    void shouldMarkConfirmedAsNoShow() {
        Booking booking = createConfirmedBooking();

        booking.markNoShow();

        assertThat(booking.getStatus()).isEqualTo(BookingStatus.NO_SHOW);
    }

    @Test
    void shouldCreateWalkInAsConfirmed() {
        LocalDateTime start = LocalDateTime.now().plusMinutes(5);
        LocalDateTime end = start.plusMinutes(30);

        Booking booking = Booking.createWalkIn(CLIENT_ID, STORE_ID, STAFF_ID, SERVICE_ID,
                start, end, TENANT_ID);

        assertThat(booking.getStatus()).isEqualTo(BookingStatus.CONFIRMED);
        assertThat(booking.getSource()).isEqualTo(BookingSource.WALK_IN);
    }

    @Test
    void shouldRejectInvalidTimeRange() {
        LocalDateTime start = LocalDateTime.now().plusDays(1);
        LocalDateTime end = start.minusMinutes(10);

        assertThatThrownBy(() ->
                Booking.create(CLIENT_ID, STORE_ID, STAFF_ID, SERVICE_ID,
                        start, end, BookingSource.APP, TENANT_ID))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("endTime must be after startTime");
    }

    @Test
    void shouldNotConfirmCompletedBooking() {
        Booking booking = createCompletedBooking();

        assertThatThrownBy(booking::confirm)
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Only PENDING bookings can be confirmed");
    }

    @Test
    void shouldNotRescheduleCancelledBooking() {
        Booking booking = createConfirmedBooking();
        booking.cancel(1440);

        LocalDateTime newStart = LocalDateTime.now().plusDays(3);
        LocalDateTime newEnd = newStart.plusMinutes(30);

        assertThatThrownBy(() -> booking.reschedule(newStart, newEnd))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Cannot reschedule");
    }

    private Booking createPendingBooking() {
        LocalDateTime start = LocalDateTime.now().plusDays(1);
        LocalDateTime end = start.plusMinutes(30);
        return Booking.create(CLIENT_ID, STORE_ID, STAFF_ID, SERVICE_ID,
                start, end, BookingSource.APP, TENANT_ID);
    }

    private Booking createConfirmedBooking() {
        Booking booking = createPendingBooking();
        booking.confirm();
        return booking;
    }

    private Booking createCompletedBooking() {
        Booking booking = createConfirmedBooking();
        booking.complete();
        return booking;
    }
}
