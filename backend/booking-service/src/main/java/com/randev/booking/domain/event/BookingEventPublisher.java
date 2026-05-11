package com.randev.booking.domain.event;

/**
 * Outbound port for publishing domain events.
 * Implemented by infrastructure layer using messaging infrastructure (e.g., Kafka, Spring Events).
 *
 * <p>Following the Dependency Inversion Principle of Clean Architecture,
 * this interface lives in the domain layer while concrete implementations
 * reside in the infrastructure layer.</p>
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface BookingEventPublisher {

    /**
     * Publishes a booking domain event to the messaging infrastructure.
     *
     * @param event the domain event to publish
     */
    void publish(BookingEvent event);
}
