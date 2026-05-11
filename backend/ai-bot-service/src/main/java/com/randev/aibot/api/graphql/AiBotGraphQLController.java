package com.randev.aibot.api.graphql;

import com.randev.aibot.application.port.in.ProcessMessageUseCase;
import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.stereotype.Controller;
import java.util.UUID;

@Controller
public class AiBotGraphQLController {
    private final ProcessMessageUseCase processMessageUseCase;
    public AiBotGraphQLController(ProcessMessageUseCase p) { this.processMessageUseCase = p; }

    @MutationMapping
    public ProcessMessageUseCase.BotResponse sendBotMessage(@Argument UUID conversationId,
                                                             @Argument UUID userId,
                                                             @Argument String channel,
                                                             @Argument String message) {
        return processMessageUseCase.processMessage(
                new ProcessMessageUseCase.ProcessMessageCommand(conversationId, userId, channel, message));
    }
}
