package com.randev.booking.domain.model;

import java.time.Instant;
import java.time.LocalDateTime;
import java.util.Objects;
import java.util.UUID;

/**
 * Booking aggregate root representing a scheduled appointment between a client
 * and a staff member for a specific service at a store.
 *
 * <p>This is the core domain entity of the booking service. It enforces business
 * invariants such as status transitions and time slot validity.</p>
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class Booking {

    private final UUID id;
    private final UUID clientId;
    private final UUID storeId;
    private UUID staffId;
    private final UUID serviceId;
    private LocalDateTime startTime;
    private LocalDateTime endTime;
    private BookingStatus status;
    private final BookingSource source;
    private String clientNotes;
    private String staffNotes;
    private final Instant createdAt;
    private Instant updatedAt;
    private UUID tenantId;

    private Booking(UUID id, UUID clientId, UUID storeId, UUID staffId,
                    UUID serviceId, LocalDateTime startTime, LocalDateTime endTime,
                    BookingStatus status, BookingSource source, String clientNotes,
                    String staffNotes, Instant createdAt, Instant updatedAt, UUID tenantId) {
        this.id = id;
        this.clientId = clientId;
        this.storeId = storeId;
        this.staffId = staffId;
        this.serviceId = serviceId;
        this.startTime = startTime;
        this.endTime = endTime;
        this.status = status;
        this.source = source;
        this.clientNotes = clientNotes;
        this.staffNotes = staffNotes;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
        this.tenantId = tenantId;
    }

    /**
     * Factory method to create a new booking in PENDING status.
     *
     * @param clientId  the client identifier
     * @param storeId   the store identifier
     * @param staffId   the staff member identifier (nullable for "any staff")
     * @param serviceId the service identifier
     * @param startTime the booking start time
     * @param endTime   the booking end time
     * @param source    the booking source channel
     * @param tenantId  the tenant identifier for multi-tenancy
     * @return a new Booking instance
     * @throws IllegalArgumentException if time slot is invalid
     */
    public static Booking create(UUID clientId, UUID storeId, UUID staffId,
                                  UUID serviceId, LocalDateTime startTime,
                                  LocalDateTime endTime, BookingSource source,
                                  UUID tenantId) {
        Objects.requireNonNull(clientId, "clientId must not be null");
        Objects.requireNonNull(storeId, "storeId must not be null");
        Objects.requireNonNull(serviceId, "serviceId must not be null");
        Objects.requireNonNull(startTime, "startTime must not be null");
        Objects.requireNonNull(endTime, "endTime must not be null");
        Objects.requireNonNull(source, "source must not be null");

        if (!endTime.isAfter(startTime)) {
            throw new IllegalArgumentException("endTime must be after startTime");
        }

        Instant now = Instant.now();
        return new Booking(
                UUID.randomUUID(), clientId, storeId, staffId, serviceId,
                startTime, endTime, BookingStatus.PENDING, source,
                null, null, now, now, tenantId
        );
    }

    /**
     * Reconstructs a booking from persisted data.
     */
    public static Booking reconstruct(UUID id, UUID clientId, UUID storeId,
                                       UUID staffId, UUID serviceId,
                                       LocalDateTime startTime, LocalDateTime endTime,
                                       BookingStatus status, BookingSource source,
                                       String clientNotes, String staffNotes,
                                       Instant createdAt, Instant updatedAt,
                                       UUID tenantId) {
        return new Booking(id, clientId, storeId, staffId, serviceId,
                startTime, endTime, status, source, clientNotes, staffNotes,
                createdAt, updatedAt, tenantId);
    }

    /**
     * Confirms a pending booking.
     *
     * @throws IllegalStateException if booking is not in PENDING status
     */
    public void confirm() {
        if (this.status != BookingStatus.PENDING) {
            throw new IllegalStateException(
                    "Only PENDING bookings can be confirmed. Current status: " + this.status);
        }
        this.status = BookingStatus.CONFIRMED;
        this.updatedAt = Instant.now();
    }

    /**
     * Cancels the booking if the cancellation window policy allows.
     *
     * @param cancellationWindowMinutes minimum minutes before start time allowed for cancellation
     * @throws IllegalStateException    if booking is already completed or cancelled
     * @throws IllegalArgumentException if outside cancellation window
     */
    public void cancel(long cancellationWindowMinutes) {
        if (this.status == BookingStatus.COMPLETED || this.status == BookingStatus.CANCELLED) {
            throw new IllegalStateException(
                    "Cannot cancel a booking with status: " + this.status);
        }

        LocalDateTime now = LocalDateTime.now();
        if (this.startTime.isBefore(now.plusMinutes(cancellationWindowMinutes))) {
            throw new IllegalArgumentException(
                    "Cancellation window has passed. Must cancel at least "
                            + cancellationWindowMinutes + " minutes before appointment.");
        }

        this.status = BookingStatus.CANCELLED;
        this.updatedAt = Instant.now();
    }

    /**
     * Reschedules the booking to a new time slot.
     *
     * @param newStartTime the new start time
     * @param newEndTime   the new end time
     * @throws IllegalStateException    if booking is completed or cancelled
     * @throws IllegalArgumentException if time slot is invalid
     */
    public void reschedule(LocalDateTime newStartTime, LocalDateTime newEndTime) {
        if (this.status == BookingStatus.COMPLETED || this.status == BookingStatus.CANCELLED) {
            throw new IllegalStateException(
                    "Cannot reschedule a booking with status: " + this.status);
        }

        if (!newEndTime.isAfter(newStartTime)) {
            throw new IllegalArgumentException("endTime must be after startTime");
        }

        this.startTime = newStartTime;
        this.endTime = newEndTime;
        this.status = BookingStatus.CONFIRMED;
        this.updatedAt = Instant.now();
    }

    /**
     * Marks the booking as completed.
     *
     * @throws IllegalStateException if booking is not in CONFIRMED status
     */
    public void complete() {
        if (this.status != BookingStatus.CONFIRMED && this.status != BookingStatus.PENDING) {
            throw new IllegalStateException(
                    "Only CONFIRMED or PENDING bookings can be completed. Current status: " + this.status);
        }
        this.status = BookingStatus.COMPLETED;
        this.updatedAt = Instant.now();
    }

    /**
     * Marks the booking as no-show.
     *
     * @throws IllegalStateException if booking is not in CONFIRMED status
     */
    public void markNoShow() {
        if (this.status != BookingStatus.CONFIRMED) {
            throw new IllegalStateException(
                    "Only CONFIRMED bookings can be marked as no-show. Current status: " + this.status);
        }
        this.status = BookingStatus.NO_SHOW;
        this.updatedAt = Instant.now();
    }

    /**
     * Walk-in booking bypasses normal scheduling — immediately confirmed.
     */
    public static Booking createWalkIn(UUID clientId, UUID storeId, UUID staffId,
                                        UUID serviceId, LocalDateTime startTime,
                                        LocalDateTime endTime, UUID tenantId) {
        Booking booking = create(clientId, storeId, staffId, serviceId,
                startTime, endTime, BookingSource.WALK_IN, tenantId);
        booking.status = BookingStatus.CONFIRMED;
        return booking;
    }

    // Getters
    public UUID getId() { return id; }
    public UUID getClientId() { return clientId; }
    public UUID getStoreId() { return storeId; }
    public UUID getStaffId() { return staffId; }
    public UUID getServiceId() { return serviceId; }
    public LocalDateTime getStartTime() { return startTime; }
    public LocalDateTime getEndTime() { return endTime; }
    public BookingStatus getStatus() { return status; }
    public BookingSource getSource() { return source; }
    public String getClientNotes() { return clientNotes; }
    public String getStaffNotes() { return staffNotes; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
    public UUID getTenantId() { return tenantId; }

    // Setters for notes
    public void setClientNotes(String clientNotes) { this.clientNotes = clientNotes; }
    public void setStaffNotes(String staffNotes) { this.staffNotes = staffNotes; }
    public void setStaffId(UUID staffId) { this.staffId = staffId; }
    public void setTenantId(UUID tenantId) { this.tenantId = tenantId; }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (!(o instanceof Booking)) return false;
        Booking booking = (Booking) o;
        return id.equals(booking.id);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id);
    }

    @Override
    public String toString() {
        return "Booking{" +
                "id=" + id +
                ", clientId=" + clientId +
                ", storeId=" + storeId +
                ", staffId=" + staffId +
                ", serviceId=" + serviceId +
                ", startTime=" + startTime +
                ", endTime=" + endTime +
                ", status=" + status +
                ", source=" + source +
                ", tenantId=" + tenantId +
                '}';
    }
}
