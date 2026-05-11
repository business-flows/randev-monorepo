package com.randev.aibot.application.port.in;

import com.randev.aibot.domain.model.BookingRequest;
import java.util.UUID;

public interface AiBookingUseCase {
    BookingResult checkAvailability(BookingRequest request);
    BookingResult confirmBooking(BookingRequest request);
    Object getMyBookings(UUID userId);

    record BookingResult(boolean success, String message, Object data) {}
}
