package com.randev.aibot.domain.model;

import java.time.Instant;

/**
 * Message within a conversation.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record BotMessage(MessageRole role, String content, Intent intent, Instant timestamp) {
    public BotMessage {
        if (intent == null) intent = Intent.UNKNOWN;
        if (timestamp == null) timestamp = Instant.now();
    }
}
