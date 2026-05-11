package com.randev.analytics;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the Analytics Service.
 * Aggregates booking data for dashboards and reporting.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication(scanBasePackages = "com.randev.analytics")
public class AnalyticsServiceApplication {
    public static void main(String[] args) { SpringApplication.run(AnalyticsServiceApplication.class, args); }
}
