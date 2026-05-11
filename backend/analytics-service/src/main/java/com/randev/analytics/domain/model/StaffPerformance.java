package com.randev.analytics.domain.model;

import java.util.UUID;

/**
 * Staff performance metrics.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record StaffPerformance(
        UUID staffId,
        String staffName,
        long totalBookings,
        long completedBookings,
        long noShowCount,
        double completionRate,
        long cancelledBookings
) {}
