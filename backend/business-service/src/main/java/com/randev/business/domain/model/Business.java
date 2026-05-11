package com.randev.business.domain.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

/**
 * Business aggregate root representing a tenant on the Randev platform.
 * A business owns stores, staff, and services.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class Business {

    private final UUID id;
    private String name;
    private String slug;
    private String description;
    private String logo;
    private BusinessStatus status;
    private final Instant createdAt;
    private Instant updatedAt;

    private Business(UUID id, String name, String slug, String description,
                     String logo, BusinessStatus status, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.name = name;
        this.slug = slug;
        this.description = description;
        this.logo = logo;
        this.status = status;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Business create(String name, String slug, String description, String logo) {
        Objects.requireNonNull(name, "name must not be null");
        Objects.requireNonNull(slug, "slug must not be null");
        if (name.isBlank()) throw new IllegalArgumentException("name must not be blank");
        if (slug.isBlank()) throw new IllegalArgumentException("slug must not be blank");

        Instant now = Instant.now();
        return new Business(UUID.randomUUID(), name, slug, description, logo,
                BusinessStatus.PENDING, now, now);
    }

    public static Business reconstruct(UUID id, String name, String slug, String description,
                                        String logo, BusinessStatus status,
                                        Instant createdAt, Instant updatedAt) {
        return new Business(id, name, slug, description, logo, status, createdAt, updatedAt);
    }

    public void activate() {
        this.status = BusinessStatus.ACTIVE;
        this.updatedAt = Instant.now();
    }

    public void suspend() {
        this.status = BusinessStatus.SUSPENDED;
        this.updatedAt = Instant.now();
    }

    public void updateDetails(String name, String description, String logo) {
        if (name != null && !name.isBlank()) this.name = name;
        if (description != null) this.description = description;
        if (logo != null) this.logo = logo;
        this.updatedAt = Instant.now();
    }

    // Getters
    public UUID getId() { return id; }
    public String getName() { return name; }
    public String getSlug() { return slug; }
    public String getDescription() { return description; }
    public String getLogo() { return logo; }
    public BusinessStatus getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Business)) return false;
        Business business = (Business) o;
        return id.equals(business.id);
    }

    @Override
    public int hashCode() { return Objects.hash(id); }

    @Override
    public String toString() {
        return "Business{id=" + id + ", name='" + name + "', slug='" + slug + "', status=" + status + "}";
    }
}
