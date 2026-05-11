package com.randev.notification.infrastructure.sender;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationChannel;
import com.randev.notification.domain.port.NotificationSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;

@Component
public class PushNotificationSender implements NotificationSender {
    private static final Logger log = LoggerFactory.getLogger(PushNotificationSender.class);
    @Override public boolean supports(NotificationChannel channel) { return channel == NotificationChannel.PUSH; }
    @Override public void send(Notification n) { log.info("Sending push to {}: {}", n.getRecipientId(), n.getContent()); }
}
