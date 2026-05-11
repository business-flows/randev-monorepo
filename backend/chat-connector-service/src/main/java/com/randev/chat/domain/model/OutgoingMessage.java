package com.randev.chat.domain.model;

import java.util.UUID;

/**
 * Outgoing message to be sent to an external platform.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record OutgoingMessage(
        UUID id,
        String externalUserId,
        String externalChatId,
        String content,
        PlatformType platform
) {
    public static OutgoingMessage create(String externalUserId, String externalChatId,
                                          String content, PlatformType platform) {
        return new OutgoingMessage(UUID.randomUUID(), externalUserId, externalChatId, content, platform);
    }
}
