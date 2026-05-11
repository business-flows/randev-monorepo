package com.randev.analytics.domain.model;

import java.time.LocalDate;
import java.util.UUID;

/**
 * Store occupancy rate for a given date.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record StoreOccupancy(
        UUID storeId,
        LocalDate date,
        int totalWorkingMinutes,
        int bookedMinutes,
        double occupancyRate
) {
    public StoreOccupancy {
        if (totalWorkingMinutes > 0) {
            occupancyRate = (double) bookedMinutes / totalWorkingMinutes * 100.0;
        } else {
            occupancyRate = 0.0;
        }
    }
}
