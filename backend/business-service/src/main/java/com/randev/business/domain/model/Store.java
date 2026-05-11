package com.randev.business.domain.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

/**
 * Store entity representing a physical location of a business.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class Store {

    private final UUID id;
    private final UUID businessId;
    private String name;
    private String address;
    private String phone;
    private String email;
    private String timezone;
    private String settings;
    private final Instant createdAt;
    private Instant updatedAt;

    private Store(UUID id, UUID businessId, String name, String address,
                  String phone, String email, String timezone, String settings,
                  Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.address = address;
        this.phone = phone;
        this.email = email;
        this.timezone = timezone;
        this.settings = settings;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Store create(UUID businessId, String name, String address,
                                String phone, String email, String timezone) {
        Objects.requireNonNull(businessId, "businessId must not be null");
        Objects.requireNonNull(name, "name must not be null");
        if (name.isBlank()) throw new IllegalArgumentException("name must not be blank");

        Instant now = Instant.now();
        return new Store(UUID.randomUUID(), businessId, name, address, phone,
                email, timezone != null ? timezone : "UTC", "{}", now, now);
    }

    public static Store reconstruct(UUID id, UUID businessId, String name, String address,
                                     String phone, String email, String timezone,
                                     String settings, Instant createdAt, Instant updatedAt) {
        return new Store(id, businessId, name, address, phone, email, timezone, settings, createdAt, updatedAt);
    }

    public void updateDetails(String name, String address, String phone, String email, String timezone) {
        if (name != null && !name.isBlank()) this.name = name;
        if (address != null) this.address = address;
        if (phone != null) this.phone = phone;
        if (email != null) this.email = email;
        if (timezone != null) this.timezone = timezone;
        this.updatedAt = Instant.now();
    }

    // Getters
    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public String getName() { return name; }
    public String getAddress() { return address; }
    public String getPhone() { return phone; }
    public String getEmail() { return email; }
    public String getTimezone() { return timezone; }
    public String getSettings() { return settings; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Store)) return false;
        Store store = (Store) o;
        return id.equals(store.id);
    }

    @Override
    public int hashCode() { return Objects.hash(id); }
}
