package com.randev.business.domain.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

/**
 * Staff entity representing an employee at a store who can provide services.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class Staff {

    private final UUID id;
    private final UUID storeId;
    private String name;
    private String email;
    private String phone;
    private StaffRole role;
    private String avatar;
    private String bio;
    private final Instant createdAt;
    private Instant updatedAt;

    private Staff(UUID id, UUID storeId, String name, String email, String phone,
                  StaffRole role, String avatar, String bio,
                  Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.storeId = storeId;
        this.name = name;
        this.email = email;
        this.phone = phone;
        this.role = role;
        this.avatar = avatar;
        this.bio = bio;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Staff create(UUID storeId, String name, String email, String phone, StaffRole role) {
        Objects.requireNonNull(storeId, "storeId must not be null");
        Objects.requireNonNull(name, "name must not be null");
        if (name.isBlank()) throw new IllegalArgumentException("name must not be blank");

        Instant now = Instant.now();
        return new Staff(UUID.randomUUID(), storeId, name, email, phone,
                role != null ? role : StaffRole.STAFF, null, null, now, now);
    }

    public static Staff reconstruct(UUID id, UUID storeId, String name, String email,
                                     String phone, StaffRole role, String avatar, String bio,
                                     Instant createdAt, Instant updatedAt) {
        return new Staff(id, storeId, name, email, phone, role, avatar, bio, createdAt, updatedAt);
    }

    public void updateDetails(String name, String email, String phone, StaffRole role, String bio) {
        if (name != null && !name.isBlank()) this.name = name;
        if (email != null) this.email = email;
        if (phone != null) this.phone = phone;
        if (role != null) this.role = role;
        if (bio != null) this.bio = bio;
        this.updatedAt = Instant.now();
    }

    // Getters
    public UUID getId() { return id; }
    public UUID getStoreId() { return storeId; }
    public String getName() { return name; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public StaffRole getRole() { return role; }
    public String getAvatar() { return avatar; }
    public String getBio() { return bio; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Staff)) return false;
        Staff staff = (Staff) o;
        return id.equals(staff.id);
    }

    @Override
    public int hashCode() { return Objects.hash(id); }
}
