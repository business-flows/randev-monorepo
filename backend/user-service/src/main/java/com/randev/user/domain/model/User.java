package com.randev.user.domain.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

/**
 * User aggregate root representing an authenticated user on the platform.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class User {
    private final UUID id;
    private String email;
    private String phone;
    private String firstName;
    private String lastName;
    private String avatar;
    private UserRole role;
    private UserStatus status;
    private final Instant createdAt;
    private Instant updatedAt;

    private User(UUID id, String email, String phone, String firstName, String lastName,
                 String avatar, UserRole role, UserStatus status, Instant createdAt, Instant updatedAt) {
        this.id = id; this.email = email; this.phone = phone; this.firstName = firstName;
        this.lastName = lastName; this.avatar = avatar; this.role = role;
        this.status = status; this.createdAt = createdAt; this.updatedAt = updatedAt;
    }

    public static User create(String email, String phone, String firstName, String lastName, UserRole role) {
        Objects.requireNonNull(email, "email must not be null");
        Instant now = Instant.now();
        return new User(UUID.randomUUID(), email, phone, firstName, lastName, null,
                role != null ? role : UserRole.CLIENT, UserStatus.ACTIVE, now, now);
    }

    public static User reconstruct(UUID id, String email, String phone, String firstName,
                                    String lastName, String avatar, UserRole role,
                                    UserStatus status, Instant createdAt, Instant updatedAt) {
        return new User(id, email, phone, firstName, lastName, avatar, role, status, createdAt, updatedAt);
    }

    public void updateProfile(String firstName, String lastName, String phone, String avatar) {
        if (firstName != null) this.firstName = firstName;
        if (lastName != null) this.lastName = lastName;
        if (phone != null) this.phone = phone;
        if (avatar != null) this.avatar = avatar;
        this.updatedAt = Instant.now();
    }

    public void assignRole(UserRole role) { this.role = role; this.updatedAt = Instant.now(); }
    public void deactivate() { this.status = UserStatus.INACTIVE; this.updatedAt = Instant.now(); }

    public UUID getId() { return id; }
    public String getEmail() { return email; }
    public String getPhone() { return phone; }
    public String getFirstName() { return firstName; }
    public String getLastName() { return lastName; }
    public String getAvatar() { return avatar; }
    public UserRole getRole() { return role; }
    public UserStatus getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }

    @Override public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof User)) return false;
        return id.equals(((User) o).id);
    }
    @Override public int hashCode() { return Objects.hash(id); }
}
