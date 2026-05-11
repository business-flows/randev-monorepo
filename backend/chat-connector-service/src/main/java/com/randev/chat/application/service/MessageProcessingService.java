package com.randev.chat.application.service;

import com.randev.chat.application.port.in.MessageProcessingUseCase;
import com.randev.chat.application.port.out.PlatformSenderPort;
import com.randev.chat.domain.model.OutgoingMessage;
import com.randev.chat.domain.model.PlatformMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import java.util.List;

@Service
public class MessageProcessingService implements MessageProcessingUseCase {

    private static final Logger log = LoggerFactory.getLogger(MessageProcessingService.class);
    private final List<PlatformSenderPort> senders;

    public MessageProcessingService(List<PlatformSenderPort> senders) {
        this.senders = senders;
    }

    @Override
    public String processIncomingMessage(PlatformMessage message) {
        log.info("Processing message from {} user {}: {}",
                message.platform(), message.externalUserId(), message.content());

        // In production: delegate to ai-bot-service via GraphQL/WebClient
        String reply = generateReply(message);

        // Send reply back through the same platform
        OutgoingMessage outgoing = OutgoingMessage.create(
                message.externalUserId(), message.externalChatId(), reply, message.platform());

        for (PlatformSenderPort sender : senders) {
            if (sender.supports(message.platform().name())) {
                sender.send(outgoing);
                break;
            }
        }
        return reply;
    }

    private String generateReply(PlatformMessage msg) {
        String lower = msg.content().toLowerCase();
        if (lower.contains("book")) return "I'd be happy to help you book! What service do you need?";
        if (lower.contains("cancel")) return "I can help you cancel. Please provide your booking reference.";
        if (lower.contains("hello") || lower.contains("hi")) return "Hello! I'm Randev Assistant. How can I help?";
        return "I understand. Could you tell me more about what you need? (book, cancel, reschedule, or check availability)";
    }
}
