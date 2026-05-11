package com.randev.booking.domain.model;

import java.time.LocalDate;
import java.util.Objects;
import java.util.UUID;

/**
 * Value object representing a query for available time slots.
 * Used as input to the availability computation engine.
 *
 * @param storeId     the store to query availability for
 * @param staffId     specific staff member (null for any staff)
 * @param serviceId   the service being booked (determines duration)
 * @param dateFrom    start date of the query range (inclusive)
 * @param dateTo      end date of the query range (inclusive)
 * @param tenantId    the tenant identifier for multi-tenancy isolation
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record AvailabilityQuery(
        UUID storeId,
        UUID staffId,
        UUID serviceId,
        LocalDate dateFrom,
        LocalDate dateTo,
        UUID tenantId
) {

    public AvailabilityQuery {
        Objects.requireNonNull(storeId, "storeId must not be null");
        Objects.requireNonNull(serviceId, "serviceId must not be null");
        Objects.requireNonNull(dateFrom, "dateFrom must not be null");
        Objects.requireNonNull(dateTo, "dateTo must not be null");
        if (dateTo.isBefore(dateFrom)) {
            throw new IllegalArgumentException("dateTo must not be before dateFrom");
        }
    }

    /**
     * Creates a query for a specific staff member.
     */
    public static AvailabilityQuery forStaff(UUID storeId, UUID staffId, UUID serviceId,
                                              LocalDate dateFrom, LocalDate dateTo, UUID tenantId) {
        return new AvailabilityQuery(storeId, staffId, serviceId, dateFrom, dateTo, tenantId);
    }

    /**
     * Creates a query for any available staff at the store.
     */
    public static AvailabilityQuery forAnyStaff(UUID storeId, UUID serviceId,
                                                 LocalDate dateFrom, LocalDate dateTo,
                                                 UUID tenantId) {
        return new AvailabilityQuery(storeId, null, serviceId, dateFrom, dateTo, tenantId);
    }
}
