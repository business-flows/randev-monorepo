package com.randev.aibot.domain.model;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Optional;
import java.util.UUID;

/**
 * Extracted booking parameters from a conversation.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record BookingRequest(
        UUID userId,
        Optional<String> serviceName,
        Optional<UUID> storeId,
        Optional<UUID> staffId,
        Optional<LocalDate> date,
        Optional<LocalTime> timePreference,
        RequestStatus status
) {
    public BookingRequest {
        if (serviceName == null) serviceName = Optional.empty();
        if (storeId == null) storeId = Optional.empty();
        if (staffId == null) staffId = Optional.empty();
        if (date == null) date = Optional.empty();
        if (timePreference == null) timePreference = Optional.empty();
        if (status == null) status = RequestStatus.INCOMPLETE;
    }

    public enum RequestStatus {
        INCOMPLETE, READY_TO_BOOK, CONFIRMED
    }

    public boolean isReady() {
        return serviceName.isPresent() && storeId.isPresent() && date.isPresent();
    }
}
