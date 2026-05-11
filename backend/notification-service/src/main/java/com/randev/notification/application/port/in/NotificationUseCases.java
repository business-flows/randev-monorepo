package com.randev.notification.application.port.in;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationChannel;
import com.randev.notification.domain.model.NotificationType;
import java.util.List;
import java.util.UUID;

public interface NotificationUseCases {
    Notification sendNotification(SendNotificationCommand cmd);
    List<Notification> getNotificationsByRecipient(UUID recipientId);
    List<Notification> getPendingNotifications();
    void processBookingEvent(BookingEventPayload event);

    record SendNotificationCommand(UUID recipientId, UUID bookingId, NotificationChannel channel,
                                    NotificationType type, String subject, String content) {}

    record BookingEventPayload(UUID bookingId, UUID clientId, UUID storeId, UUID staffId,
                                String eventType, String startTime, String status) {}
}
