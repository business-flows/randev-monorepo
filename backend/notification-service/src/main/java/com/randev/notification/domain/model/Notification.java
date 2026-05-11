package com.randev.notification.domain.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;

/**
 * Notification aggregate representing a message to be delivered to a user.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class Notification {
    private final UUID id;
    private final UUID recipientId;
    private final UUID bookingId;
    private final NotificationChannel channel;
    private final NotificationType type;
    private String subject;
    private String content;
    private NotificationStatus status;
    private final Instant createdAt;
    private Instant sentAt;

    private Notification(UUID id, UUID recipientId, UUID bookingId, NotificationChannel channel,
                         NotificationType type, String subject, String content,
                         NotificationStatus status, Instant createdAt, Instant sentAt) {
        this.id = id; this.recipientId = recipientId; this.bookingId = bookingId;
        this.channel = channel; this.type = type; this.subject = subject;
        this.content = content; this.status = status; this.createdAt = createdAt; this.sentAt = sentAt;
    }

    public static Notification create(UUID recipientId, UUID bookingId, NotificationChannel channel,
                                       NotificationType type, String subject, String content) {
        Objects.requireNonNull(recipientId, "recipientId required");
        Objects.requireNonNull(channel, "channel required");
        return new Notification(UUID.randomUUID(), recipientId, bookingId, channel, type,
                subject, content, NotificationStatus.PENDING, Instant.now(), null);
    }

    public void markSent() { this.status = NotificationStatus.SENT; this.sentAt = Instant.now(); }
    public void markFailed() { this.status = NotificationStatus.FAILED; }

    // Getters
    public UUID getId() { return id; }
    public UUID getRecipientId() { return recipientId; }
    public UUID getBookingId() { return bookingId; }
    public NotificationChannel getChannel() { return channel; }
    public NotificationType getType() { return type; }
    public String getSubject() { return subject; }
    public String getContent() { return content; }
    public NotificationStatus getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getSentAt() { return sentAt; }
}
