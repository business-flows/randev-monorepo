package com.randev.analytics.domain.model;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Revenue statistics for a time period.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record RevenueStats(
        LocalDate date,
        BigDecimal totalRevenue,
        long bookingCount,
        BigDecimal averageRevenuePerBooking
) {
    public RevenueStats {
        if (bookingCount > 0 && totalRevenue != null) {
            averageRevenuePerBooking = totalRevenue.divide(BigDecimal.valueOf(bookingCount), 2, java.math.RoundingMode.HALF_UP);
        } else {
            averageRevenuePerBooking = BigDecimal.ZERO;
        }
    }
}
