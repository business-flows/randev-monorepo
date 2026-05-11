package com.randev.analytics.application.port.in;

import com.randev.analytics.domain.model.*;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface AnalyticsQueries {
    List<BookingStats> getBookingStatsByDay(UUID storeId, LocalDate from, LocalDate to);
    List<BookingStats> getBookingStatsBySource(UUID storeId, LocalDate from, LocalDate to);
    List<RevenueStats> getRevenueStats(UUID storeId, LocalDate from, LocalDate to);
    List<StaffPerformance> getStaffPerformance(UUID storeId, LocalDate from, LocalDate to);
    List<StoreOccupancy> getStoreOccupancy(UUID storeId, LocalDate from, LocalDate to);
    DashboardSummary getDashboardSummary(UUID storeId);

    record DashboardSummary(long totalBookings, long todayBookings, double completionRate,
                             java.math.BigDecimal monthRevenue, int activeStaffCount) {}
}
