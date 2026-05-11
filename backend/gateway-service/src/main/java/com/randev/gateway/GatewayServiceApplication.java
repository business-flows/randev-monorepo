package com.randev.gateway;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the API Gateway Service.
 * Routes requests to all microservices with JWT auth and rate limiting.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication
public class GatewayServiceApplication {
    public static void main(String[] args) { SpringApplication.run(GatewayServiceApplication.class, args); }
}
