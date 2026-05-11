package com.randev.notification.infrastructure.persistence.entity;

import com.randev.notification.domain.model.NotificationChannel;
import com.randev.notification.domain.model.NotificationStatus;
import com.randev.notification.domain.model.NotificationType;
import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "notifications", indexes = {
    @Index(name = "idx_notif_recipient", columnList = "recipient_id"),
    @Index(name = "idx_notif_status", columnList = "status")
})
public class NotificationEntity {
    @Id private UUID id;
    @Column(name = "recipient_id", nullable = false) private UUID recipientId;
    @Column(name = "booking_id") private UUID bookingId;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20) private NotificationChannel channel;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 30) private NotificationType type;
    @Column private String subject;
    @Column(columnDefinition = "TEXT") private String content;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20) private NotificationStatus status;
    @Column(nullable = false, updatable = false) private Instant createdAt;
    @Column private Instant sentAt;

    public NotificationEntity() {}
    public UUID getId() { return id; } public void setId(UUID id) { this.id = id; }
    public UUID getRecipientId() { return recipientId; } public void setRecipientId(UUID r) { this.recipientId = r; }
    public UUID getBookingId() { return bookingId; } public void setBookingId(UUID b) { this.bookingId = b; }
    public NotificationChannel getChannel() { return channel; } public void setChannel(NotificationChannel c) { this.channel = c; }
    public NotificationType getType() { return type; } public void setType(NotificationType t) { this.type = t; }
    public String getSubject() { return subject; } public void setSubject(String s) { this.subject = s; }
    public String getContent() { return content; } public void setContent(String c) { this.content = c; }
    public NotificationStatus getStatus() { return status; } public void setStatus(NotificationStatus s) { this.status = s; }
    public Instant getCreatedAt() { return createdAt; } public void setCreatedAt(Instant i) { this.createdAt = i; }
    public Instant getSentAt() { return sentAt; } public void setSentAt(Instant i) { this.sentAt = i; }
}
