package com.randev.booking.application.port.in;

import com.randev.booking.domain.model.TimeSlot;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

/**
 * Inbound port for computing available time slots for booking.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface GetAvailabilityUseCase {

    /**
     * Computes available time slots for a given store, staff, service, and date range.
     *
     * @param command the availability query
     * @return list of available time slots
     */
    List<TimeSlot> getAvailability(GetAvailabilityCommand command);

    /**
     * Command object for availability queries.
     */
    record GetAvailabilityCommand(
            UUID storeId,
            UUID staffId,
            UUID serviceId,
            LocalDate dateFrom,
            LocalDate dateTo,
            UUID tenantId
    ) {}
}
