package com.randev.analytics.api.graphql;

import com.randev.analytics.application.port.in.AnalyticsQueries;
import com.randev.analytics.domain.model.*;
import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.stereotype.Controller;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Controller
public class AnalyticsGraphQLController {
    private final AnalyticsQueries analyticsQueries;
    public AnalyticsGraphQLController(AnalyticsQueries a) { this.analyticsQueries = a; }

    @QueryMapping public List<BookingStats> bookingStatsByDay(@Argument UUID storeId, @Argument String from, @Argument String to) {
        return analyticsQueries.getBookingStatsByDay(storeId, LocalDate.parse(from), LocalDate.parse(to));
    }
    @QueryMapping public List<RevenueStats> revenueStats(@Argument UUID storeId, @Argument String from, @Argument String to) {
        return analyticsQueries.getRevenueStats(storeId, LocalDate.parse(from), LocalDate.parse(to));
    }
    @QueryMapping public List<StaffPerformance> staffPerformance(@Argument UUID storeId, @Argument String from, @Argument String to) {
        return analyticsQueries.getStaffPerformance(storeId, LocalDate.parse(from), LocalDate.parse(to));
    }
    @QueryMapping public List<StoreOccupancy> storeOccupancy(@Argument UUID storeId, @Argument String from, @Argument String to) {
        return analyticsQueries.getStoreOccupancy(storeId, LocalDate.parse(from), LocalDate.parse(to));
    }
    @QueryMapping public AnalyticsQueries.DashboardSummary dashboardSummary(@Argument UUID storeId) {
        return analyticsQueries.getDashboardSummary(storeId);
    }
}
