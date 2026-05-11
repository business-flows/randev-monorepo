package com.randev.aibot.infrastructure.persistence.entity;

import com.randev.aibot.domain.model.ConversationStatus;
import jakarta.persistence.*;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "conversations")
public class ConversationEntity {
    @Id private UUID id;
    @Column(name = "user_id", nullable = false) private UUID userId;
    @Column(nullable = false) private String channel;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20) private ConversationStatus status;
    @OneToMany(mappedBy = "conversation", cascade = CascadeType.ALL, orphanRemoval = true, fetch = FetchType.EAGER)
    private List<MessageEntity> messages = new ArrayList<>();
    @Column(nullable = false, updatable = false) private Instant createdAt;
    @Column(nullable = false) private Instant updatedAt;

    public ConversationEntity() {}
    public UUID getId() { return id; } public void setId(UUID id) { this.id = id; }
    public UUID getUserId() { return userId; } public void setUserId(UUID v) { this.userId = v; }
    public String getChannel() { return channel; } public void setChannel(String v) { this.channel = v; }
    public ConversationStatus getStatus() { return status; } public void setStatus(ConversationStatus v) { this.status = v; }
    public List<MessageEntity> getMessages() { return messages; } public void setMessages(List<MessageEntity> v) { this.messages = v; }
    public Instant getCreatedAt() { return createdAt; } public void setCreatedAt(Instant v) { this.createdAt = v; }
    public Instant getUpdatedAt() { return updatedAt; } public void setUpdatedAt(Instant v) { this.updatedAt = v; }
}
