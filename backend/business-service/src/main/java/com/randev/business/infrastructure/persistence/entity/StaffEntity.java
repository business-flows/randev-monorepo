package com.randev.business.infrastructure.persistence.entity;

import com.randev.business.domain.model.StaffRole;

import jakarta.persistence.*;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "staff", indexes = {
        @Index(name = "idx_staff_store", columnList = "store_id")
})
public class StaffEntity {
    @Id private UUID id;
    @Column(name = "store_id", nullable = false) private UUID storeId;
    @Column(nullable = false) private String name;
    @Column private String email;
    @Column private String phone;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20) private StaffRole role;
    @Column private String avatar;
    @Column(columnDefinition = "TEXT") private String bio;
    @Column(nullable = false, updatable = false) private Instant createdAt;
    @Column(nullable = false) private Instant updatedAt;

    public StaffEntity() {}

    public UUID getId() { return id; }
    public void setId(UUID id) { this.id = id; }
    public UUID getStoreId() { return storeId; }
    public void setStoreId(UUID storeId) { this.storeId = storeId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }
    public String getPhone() { return phone; }
    public void setPhone(String phone) { this.phone = phone; }
    public StaffRole getRole() { return role; }
    public void setRole(StaffRole role) { this.role = role; }
    public String getAvatar() { return avatar; }
    public void setAvatar(String avatar) { this.avatar = avatar; }
    public String getBio() { return bio; }
    public void setBio(String bio) { this.bio = bio; }
    public Instant getCreatedAt() { return createdAt; }
    public void setCreatedAt(Instant createdAt) { this.createdAt = createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Instant updatedAt) { this.updatedAt = updatedAt; }
}
