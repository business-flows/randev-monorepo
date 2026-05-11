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
 * Webhook controller for Facebook Messenger incoming messages.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@RestController
@RequestMapping("/webhooks/messenger")
public class MessengerWebhookController {
    private static final Logger log = LoggerFactory.getLogger(MessengerWebhookController.class);
    private final MessageProcessingUseCase processingUseCase;
    public MessengerWebhookController(MessageProcessingUseCase p) { this.processingUseCase = p; }

    @PostMapping
    public ResponseEntity<String> receiveMessage(@RequestBody Map<String, Object> payload) {
        log.info("Messenger payload: {}", payload);
        // Extract sender and message from payload
        String reply = "Received";
        return ResponseEntity.ok(reply);
    }

    @GetMapping
    public ResponseEntity<String> verify(@RequestParam("hub.mode") String mode,
                                          @RequestParam("hub.verify_token") String token,
                                          @RequestParam("hub.challenge") String challenge) {
        return ResponseEntity.ok(challenge);
    }
}
