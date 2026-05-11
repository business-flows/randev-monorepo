package com.randev.business;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the Business Service microservice.
 * Manages businesses, stores, staff, and service catalogs.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication(scanBasePackages = "com.randev.business")
public class BusinessServiceApplication {

    public static void main(String[] args) {
        SpringApplication.run(BusinessServiceApplication.class, args);
    }
}
