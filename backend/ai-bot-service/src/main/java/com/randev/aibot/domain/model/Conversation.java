package com.randev.aibot.domain.model;

import java.time.Instant;
import java.util.*;

/**
 * Conversation aggregate for AI bot interactions.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public final class Conversation {
    private final UUID id;
    private final UUID userId;
    private final String channel;
    private final List<BotMessage> messages;
    private ConversationStatus status;
    private final Instant createdAt;
    private Instant updatedAt;

    private Conversation(UUID id, UUID userId, String channel, List<BotMessage> messages,
                         ConversationStatus status, Instant createdAt, Instant updatedAt) {
        this.id = id; this.userId = userId; this.channel = channel;
        this.messages = new ArrayList<>(messages);
        this.status = status; this.createdAt = createdAt; this.updatedAt = updatedAt;
    }

    public static Conversation start(UUID userId, String channel) {
        Objects.requireNonNull(userId, "userId required");
        Objects.requireNonNull(channel, "channel required");
        Instant now = Instant.now();
        return new Conversation(UUID.randomUUID(), userId, channel, new ArrayList<>(),
                ConversationStatus.ACTIVE, now, now);
    }

    public void addMessage(MessageRole role, String content, Intent intent) {
        messages.add(new BotMessage(role, content, intent, Instant.now()));
        updatedAt = Instant.now();
    }

    public void close() { this.status = ConversationStatus.CLOSED; this.updatedAt = Instant.now(); }

    public UUID getId() { return id; }
    public UUID getUserId() { return userId; }
    public String getChannel() { return channel; }
    public List<BotMessage> getMessages() { return Collections.unmodifiableList(messages); }
    public ConversationStatus getStatus() { return status; }
    public Instant getCreatedAt() { return createdAt; }
    public Instant getUpdatedAt() { return updatedAt; }
}
