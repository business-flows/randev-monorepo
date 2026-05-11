package com.randev.notification.api.graphql;

import com.randev.notification.application.port.in.NotificationUseCases;
import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationChannel;
import com.randev.notification.domain.model.NotificationType;
import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.stereotype.Controller;
import java.util.List;
import java.util.UUID;

@Controller
public class NotificationGraphQLController {
    private final NotificationUseCases notificationUseCases;
    public NotificationGraphQLController(NotificationUseCases n) { this.notificationUseCases = n; }

    @QueryMapping public List<Notification> notifications(@Argument UUID recipientId) {
        return notificationUseCases.getNotificationsByRecipient(recipientId);
    }

    @MutationMapping public Notification sendNotification(@Argument UUID recipientId, @Argument UUID bookingId,
            @Argument NotificationChannel channel, @Argument NotificationType type, @Argument String subject, @Argument String content) {
        return notificationUseCases.sendNotification(
                new NotificationUseCases.SendNotificationCommand(recipientId, bookingId, channel, type, subject, content));
    }
}
