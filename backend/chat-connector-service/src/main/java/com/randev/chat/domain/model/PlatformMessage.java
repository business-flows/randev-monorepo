package com.randev.chat.domain.model;

import java.time.Instant;
import java.util.UUID;

/**
 * Normalized message from any external chat platform.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record PlatformMessage(
        UUID id,
        String externalUserId,
        String externalChatId,
        String content,
        PlatformType platform,
        String rawPayload,
        Instant receivedAt
) {
    public static PlatformMessage incoming(String externalUserId, String externalChatId,
                                            String content, PlatformType platform, String rawPayload) {
        return new PlatformMessage(UUID.randomUUID(), externalUserId, externalChatId,
                content, platform, rawPayload, Instant.now());
    }
}
