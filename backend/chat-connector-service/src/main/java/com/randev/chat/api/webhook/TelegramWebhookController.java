package com.randev.chat.api.webhook;

import com.randev.chat.application.port.in.MessageProcessingUseCase;
import com.randev.chat.domain.model.PlatformMessage;
import com.randev.chat.domain.model.PlatformType;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

/**
 * Webhook controller for Telegram Bot API incoming messages.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@RestController
@RequestMapping("/webhooks/telegram")
public class TelegramWebhookController {
    private static final Logger log = LoggerFactory.getLogger(TelegramWebhookController.class);
    private final MessageProcessingUseCase processingUseCase;
    public TelegramWebhookController(MessageProcessingUseCase p) { this.processingUseCase = p; }

    @PostMapping("/{botToken}")
    public ResponseEntity<String> receiveUpdate(@PathVariable String botToken,
                                                 @RequestBody Map<String, Object> update) {
        log.info("Telegram update: {}", update);
        try {
            Map<String, Object> message = (Map<String, Object>) update.get("message");
            Map<String, Object> from = (Map<String, Object>) message.get("from");
            Map<String, Object> chat = (Map<String, Object>) message.get("chat");
            String text = (String) message.get("text");
            String userId = String.valueOf(from.get("id"));
            String chatId = String.valueOf(chat.get("id"));

            PlatformMessage pm = PlatformMessage.incoming(userId, chatId, text, PlatformType.TELEGRAM, update.toString());
            processingUseCase.processIncomingMessage(pm);
        } catch (Exception e) {
            log.error("Error processing Telegram update", e);
        }
        return ResponseEntity.ok("OK");
    }
}
