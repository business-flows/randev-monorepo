package com.randev.notification.infrastructure.messaging;

import com.randev.notification.application.port.in.NotificationUseCases;
import com.randev.notification.application.port.in.NotificationUseCases.BookingEventPayload;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

@Component
public class BookingEventListener {
    private final NotificationUseCases notificationUseCases;
    public BookingEventListener(NotificationUseCases notificationUseCases) { this.notificationUseCases = notificationUseCases; }

    @KafkaListener(topics = "booking.events", groupId = "notification-service")
    public void onBookingEvent(BookingEventPayload event) {
        notificationUseCases.processBookingEvent(event);
    }
}
