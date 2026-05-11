package com.randev.business.domain.model;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

/**
 * Service entity representing a service offering at a store.
 * Services define what a staff member can be booked for.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class ServiceEntity {

    private final UUID id;
    private final UUID storeId;
    private String name;
    private String description;
    private int durationMinutes;
    private BigDecimal price;
    private int bufferMinutes;
    private ServiceCategory category;
    private final Instant createdAt;
    private Instant updatedAt;

    private ServiceEntity(UUID id, UUID storeId, String name, String description,
                          int durationMinutes, BigDecimal price, int bufferMinutes,
                          ServiceCategory category, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.storeId = storeId;
        this.name = name;
        this.description = description;
        this.durationMinutes = durationMinutes;
        this.price = price;
        this.bufferMinutes = bufferMinutes;
        this.category = category;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static ServiceEntity create(UUID storeId, String name, String description,
                                        int durationMinutes, BigDecimal price,
                                        int bufferMinutes, ServiceCategory category) {
        Objects.requireNonNull(storeId, "storeId must not be null");
        Objects.requireNonNull(name, "name must not be null");
        if (name.isBlank()) throw new IllegalArgumentException("name must not be blank");
        if (durationMinutes <= 0) throw new IllegalArgumentException("duration must be positive");

        Instant now = Instant.now();
        return new ServiceEntity(UUID.randomUUID(), storeId, name, description,
                durationMinutes, price != null ? price : BigDecimal.ZERO,
                Math.max(bufferMinutes, 0),
                category != null ? category : ServiceCategory.OTHER, now, now);
    }

    public static ServiceEntity reconstruct(UUID id, UUID storeId, String name, String description,
                                             int durationMinutes, BigDecimal price,
                                             int bufferMinutes, ServiceCategory category,
                                             Instant createdAt, Instant updatedAt) {
        return new ServiceEntity(id, storeId, name, description, durationMinutes,
                price, bufferMinutes, category, createdAt, updatedAt);
    }

    public void updateDetails(String name, String description, int durationMinutes,
                               BigDecimal price, int bufferMinutes, ServiceCategory category) {
        if (name != null && !name.isBlank()) this.name = name;
        if (description != null) this.description = description;
        if (durationMinutes > 0) this.durationMinutes = durationMinutes;
        if (price != null) this.price = price;
        if (bufferMinutes >= 0) this.bufferMinutes = bufferMinutes;
        if (category != null) this.category = category;
        this.updatedAt = Instant.now();
    }

    // Getters
    public UUID getId() { return id; }
    public UUID getStoreId() { return storeId; }
    public String getName() { return name; }
    public String getDescription() { return description; }
    public int getDurationMinutes() { return durationMinutes; }
    public BigDecimal getPrice() { return price; }
    public int getBufferMinutes() { return bufferMinutes; }
    public ServiceCategory getCategory() { return category; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof ServiceEntity)) return false;
        ServiceEntity that = (ServiceEntity) o;
        return id.equals(that.id);
    }

    @Override
    public int hashCode() { return Objects.hash(id); }
}
