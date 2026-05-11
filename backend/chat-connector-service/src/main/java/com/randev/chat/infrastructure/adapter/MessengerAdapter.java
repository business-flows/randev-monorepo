package com.randev.chat.infrastructure.adapter;

import com.randev.chat.application.port.out.PlatformSenderPort;
import com.randev.chat.domain.model.OutgoingMessage;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

/**
 * Facebook Messenger adapter using Graph API.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Component
public class MessengerAdapter implements PlatformSenderPort {
    private static final Logger log = LoggerFactory.getLogger(MessengerAdapter.class);
    @Override public boolean supports(String platformType) { return "MESSENGER".equals(platformType); }
    @Override public void send(OutgoingMessage msg) { log.info("[Messenger] To {}: {}", msg.externalUserId(), msg.content()); }
}
