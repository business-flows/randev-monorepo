package com.randev.booking;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the Booking Service microservice.
 * Handles booking lifecycle, availability computation, and calendar views.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication(scanBasePackages = "com.randev.booking")
public class BookingServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(BookingServiceApplication.class, args);
    }
}
