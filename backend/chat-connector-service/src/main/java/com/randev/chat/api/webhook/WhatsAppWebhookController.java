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
 * Webhook controller for WhatsApp (Twilio) incoming messages.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@RestController
@RequestMapping("/webhooks/whatsapp")
public class WhatsAppWebhookController {
    private static final Logger log = LoggerFactory.getLogger(WhatsAppWebhookController.class);
    private final MessageProcessingUseCase processingUseCase;
    public WhatsAppWebhookController(MessageProcessingUseCase p) { this.processingUseCase = p; }

    @PostMapping
    public ResponseEntity<String> receiveMessage(@RequestParam Map<String, String> params) {
        String from = params.get("From");
        String body = params.get("Body");
        log.info("WhatsApp message from {}: {}", from, body);
        PlatformMessage msg = PlatformMessage.incoming(from, from, body, PlatformType.WHATSAPP, params.toString());
        processingUseCase.processIncomingMessage(msg);
        return ResponseEntity.ok("OK");
    }

    @GetMapping
    public ResponseEntity<String> verifyWebhook(@RequestParam("hub.mode") String mode,
                                                 @RequestParam("hub.challenge") String challenge) {
        if ("subscribe".equals(mode)) return ResponseEntity.ok(challenge);
        return ResponseEntity.badRequest().body("Invalid");
    }
}
