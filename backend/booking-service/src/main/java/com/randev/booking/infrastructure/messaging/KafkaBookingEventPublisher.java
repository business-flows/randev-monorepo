package com.randev.booking.infrastructure.messaging;

import com.randev.booking.domain.event.BookingEvent;
import com.randev.booking.domain.event.BookingEventPublisher;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.stereotype.Component;

/**
 * Kafka-based implementation of {@link BookingEventPublisher}.
 * Publishes booking domain events to the Kafka messaging backbone.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Component
public class KafkaBookingEventPublisher implements BookingEventPublisher {

    private static final Logger logger = LoggerFactory.getLogger(KafkaBookingEventPublisher.class);
    private static final String TOPIC = "booking.events";

    private final KafkaTemplate<String, Object> kafkaTemplate;

    public KafkaBookingEventPublisher(KafkaTemplate<String, Object> kafkaTemplate) {
        this.kafkaTemplate = kafkaTemplate;
    }

    @Override
    public void publish(BookingEvent event) {
        logger.info("Publishing booking event: {} for booking {}",
                event.getEventType(), event.getBookingId());
        try {
            kafkaTemplate.send(TOPIC, event.getBookingId().toString(), event.toPayload());
        } catch (Exception e) {
            logger.error("Failed to publish booking event: {}", event.getEventId(), e);
            // In production, implement retry logic or dead-letter queue
        }
    }
}
