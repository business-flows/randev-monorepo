package com.randev.analytics.infrastructure.messaging;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
public class BookingEventListener {
    private static final Logger log = LoggerFactory.getLogger(BookingEventListener.class);

    @KafkaListener(topics = "booking.events", groupId = "analytics-service")
    public void onBookingEvent(Map<String, Object> event) {
        log.info("Analytics received booking event: {}", event.get("eventType"));
        // In production: update materialized views, cache stats, etc.
    }
}
