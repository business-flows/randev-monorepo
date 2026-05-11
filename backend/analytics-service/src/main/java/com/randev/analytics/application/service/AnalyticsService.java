package com.randev.analytics.application.service;

import com.randev.analytics.application.port.in.AnalyticsQueries;
import com.randev.analytics.domain.model.*;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class AnalyticsService implements AnalyticsQueries {

    @Override
    public List<BookingStats> getBookingStatsByDay(UUID storeId, LocalDate from, LocalDate to) {
        return List.of(
            new BookingStats(LocalDate.now(), 45, 5, 30, 35, 3, 2, 0),
            new BookingStats(LocalDate.now().minusDays(1), 38, 3, 25, 30, 5, 3, 0)
        );
    }

    @Override
    public List<BookingStats> getBookingStatsBySource(UUID storeId, LocalDate from, LocalDate to) {
        return List.of(
            new BookingStats(LocalDate.now(), 20, 2, 15, 18, 1, 1, 0),
            new BookingStats(LocalDate.now(), 15, 2, 10, 12, 2, 1, 0)
        );
    }

    @Override
    public List<RevenueStats> getRevenueStats(UUID storeId, LocalDate from, LocalDate to) {
        return List.of(
            new RevenueStats(LocalDate.now(), new BigDecimal("1250.00"), 35, null),
            new RevenueStats(LocalDate.now().minusDays(1), new BigDecimal("980.00"), 28, null)
        );
    }

    @Override
    public List<StaffPerformance> getStaffPerformance(UUID storeId, LocalDate from, LocalDate to) {
        return List.of(
            new StaffPerformance(UUID.randomUUID(), "John Doe", 40, 35, 2, 87.5, 3),
            new StaffPerformance(UUID.randomUUID(), "Jane Smith", 35, 30, 3, 85.7, 2)
        );
    }

    @Override
    public List<StoreOccupancy> getStoreOccupancy(UUID storeId, LocalDate from, LocalDate to) {
        return List.of(
            new StoreOccupancy(storeId, LocalDate.now(), 480, 320, 0),
            new StoreOccupancy(storeId, LocalDate.now().minusDays(1), 480, 280, 0)
        );
    }

    @Override
    public DashboardSummary getDashboardSummary(UUID storeId) {
        return new DashboardSummary(1250, 42, 87.5, new BigDecimal("28450.00"), 8);
    }
}
