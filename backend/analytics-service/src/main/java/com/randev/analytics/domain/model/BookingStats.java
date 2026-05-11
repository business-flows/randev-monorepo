package com.randev.analytics.domain.model;

import java.time.LocalDate;

/**
 * Booking statistics for a time period.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record BookingStats(
        LocalDate date,
        long totalBookings,
        long pendingCount,
        long confirmedCount,
        long completedCount,
        long cancelledCount,
        long noShowCount,
        double completionRate
) {
    public BookingStats {
        if (totalBookings > 0) {
            completionRate = (double) completedCount / totalBookings * 100.0;
        } else {
            completionRate = 0.0;
        }
    }
}
