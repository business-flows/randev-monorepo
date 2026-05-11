package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.Booking;

import java.util.UUID;

/**
 * Inbound port for cancelling an existing booking.
 * Validates the cancellation window policy before allowing cancellation.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface CancelBookingUseCase {

    /**
     * Cancels a booking within the allowed cancellation window.
     *
     * @param command the cancel command
     * @return the cancelled booking
     * @throws com.randev.booking.domain.exception.BookingNotFoundException if booking not found
     * @throws IllegalStateException                                       if cancellation window has passed
     */
    Booking cancel(CancelBookingCommand command);

    /**
     * Command object for cancelling a booking.
     */
    record CancelBookingCommand(
            UUID bookingId,
            UUID cancelledByUserId,
            String reason,
            long cancellationWindowMinutes
    ) {}
}
