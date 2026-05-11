package com.randev.aibot.application.service;

import com.randev.aibot.application.port.in.ProcessMessageUseCase;
import com.randev.aibot.domain.model.*;
import com.randev.aibot.domain.nlp.NlpEngine;
import com.randev.aibot.domain.repository.ConversationRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.UUID;

@Service
@Transactional
public class ProcessMessageService implements ProcessMessageUseCase {

    private final ConversationRepository conversationRepository;
    private final NlpEngine nlpEngine;

    public ProcessMessageService(ConversationRepository conversationRepository) {
        this.conversationRepository = conversationRepository;
        this.nlpEngine = new NlpEngine();
    }

    @Override
    public BotResponse processMessage(ProcessMessageCommand cmd) {
        Conversation conversation;
        if (cmd.conversationId() != null) {
            conversation = conversationRepository.findById(cmd.conversationId())
                    .orElseGet(() -> Conversation.start(cmd.userId(), cmd.channel()));
        } else {
            conversation = Conversation.start(cmd.userId(), cmd.channel());
        }

        Intent intent = nlpEngine.recognizeIntent(cmd.message());
        conversation.addMessage(MessageRole.USER, cmd.message(), intent);

        String reply = generateReply(intent, cmd.message());
        conversation.addMessage(MessageRole.BOT, reply, Intent.UNKNOWN);

        conversationRepository.save(conversation);
        return new BotResponse(reply, intent.name().toLowerCase(), null);
    }

    private String generateReply(Intent intent, String message) {
        return switch (intent) {
            case BOOK -> "I'd be happy to help you book an appointment. What service are you looking for?";
            case CANCEL -> "I can help you cancel a booking. Could you provide the booking reference?";
            case RESCHEDULE -> "I can help reschedule. Which booking would you like to change?";
            case CHECK_AVAILABILITY -> "What date and service are you looking for? I can check availability.";
            case GET_BOOKINGS -> "Let me fetch your upcoming bookings for you.";
            case HELP -> "I can help you: book appointments, check availability, cancel or reschedule bookings, and view your appointments.";
            case GREETING -> "Hello! I'm Randev, your booking assistant. How can I help you today?";
            case UNKNOWN -> "I'm not sure I understood. Could you rephrase? I can help with booking, canceling, or checking availability.";
        };
    }
}
