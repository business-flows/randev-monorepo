package com.randev.aibot.infrastructure.persistence.entity;

import com.randev.aibot.domain.model.Intent;
import com.randev.aibot.domain.model.MessageRole;
import jakarta.persistence.*;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "conversation_messages")
public class MessageEntity {
    @Id private UUID id = UUID.randomUUID();
    @ManyToOne @JoinColumn(name = "conversation_id", nullable = false) private ConversationEntity conversation;
    @Enumerated(EnumType.STRING) @Column(nullable = false, length = 20) private MessageRole role;
    @Column(columnDefinition = "TEXT") private String content;
    @Enumerated(EnumType.STRING) @Column(length = 30) private Intent intent;
    @Column(nullable = false) private Instant timestamp = Instant.now();

    public MessageEntity() {}
    public UUID getId() { return id; } public void setId(UUID v) { this.id = v; }
    public ConversationEntity getConversation() { return conversation; } public void setConversation(ConversationEntity v) { this.conversation = v; }
    public MessageRole getRole() { return role; } public void setRole(MessageRole v) { this.role = v; }
    public String getContent() { return content; } public void setContent(String v) { this.content = v; }
    public Intent getIntent() { return intent; } public void setIntent(Intent v) { this.intent = v; }
    public Instant getTimestamp() { return timestamp; } public void setTimestamp(Instant v) { this.timestamp = v; }
}
