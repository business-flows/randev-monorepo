package com.randev.aibot.application.port.in;

import com.randev.aibot.domain.model.Conversation;
import java.util.UUID;

public interface ProcessMessageUseCase {
    BotResponse processMessage(ProcessMessageCommand command);

    record ProcessMessageCommand(UUID conversationId, UUID userId, String channel, String message) {}
    record BotResponse(String reply, String action, Object data) {}
}
