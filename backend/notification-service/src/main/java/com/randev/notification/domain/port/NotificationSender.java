package com.randev.notification.domain.port;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationChannel;

/**
 * Outbound port for sending notifications via specific channels.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface NotificationSender {
    boolean supports(NotificationChannel channel);
    void send(Notification notification) throws Exception;
}
