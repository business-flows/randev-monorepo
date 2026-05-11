package com.randev.notification;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the Notification Service.
 * Listens to booking events and sends SMS, Email, Push notifications.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication(scanBasePackages = "com.randev.notification")
public class NotificationServiceApplication {
    public static void main(String[] args) { SpringApplication.run(NotificationServiceApplication.class, args); }
}
