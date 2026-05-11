package com.randev.booking.infrastructure.persistence.mapper;

import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingStatus;
import com.randev.booking.domain.model.BookingSource;
import com.randev.booking.infrastructure.persistence.entity.BookingEntity;

import org.springframework.stereotype.Component;

/**
 * Maps between Booking domain model and BookingEntity JPA entity.
 * Separated from the domain to keep domain framework-free.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Component
public class BookingMapper {

    /**
     * Converts a JPA entity to a domain model (reconstruct).
     */
    public Booking toDomain(BookingEntity entity) {
        if (entity == null) return null;
        return Booking.reconstruct(
                entity.getId(),
                entity.getClientId(),
                entity.getStoreId(),
                entity.getStaffId(),
                entity.getServiceId(),
                entity.getStartTime(),
                entity.getEndTime(),
                entity.getStatus(),
                entity.getSource(),
                entity.getClientNotes(),
                entity.getStaffNotes(),
                entity.getCreatedAt(),
                entity.getUpdatedAt(),
                entity.getTenantId()
        );
    }

    /**
     * Converts a domain model to a JPA entity.
     */
    public BookingEntity toEntity(Booking domain) {
        if (domain == null) return null;
        BookingEntity entity = new BookingEntity();
        entity.setId(domain.getId());
        entity.setClientId(domain.getClientId());
        entity.setStoreId(domain.getStoreId());
        entity.setStaffId(domain.getStaffId());
        entity.setServiceId(domain.getServiceId());
        entity.setStartTime(domain.getStartTime());
        entity.setEndTime(domain.getEndTime());
        entity.setStatus(domain.getStatus());
        entity.setSource(domain.getSource());
        entity.setClientNotes(domain.getClientNotes());
        entity.setStaffNotes(domain.getStaffNotes());
        entity.setCreatedAt(domain.getCreatedAt());
        entity.setUpdatedAt(domain.getUpdatedAt());
        entity.setTenantId(domain.getTenantId());
        return entity;
    }
}
