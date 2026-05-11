package com.randev.notification.application.service;

import com.randev.notification.application.port.in.NotificationUseCases;
import com.randev.notification.domain.model.*;
import com.randev.notification.domain.port.NotificationSender;
import com.randev.notification.domain.repository.NotificationRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.List;
import java.util.UUID;

@Service
@Transactional
public class NotificationService implements NotificationUseCases {

    private final NotificationRepository notificationRepository;
    private final List<NotificationSender> senders;

    public NotificationService(NotificationRepository notificationRepository,
                                List<NotificationSender> senders) {
        this.notificationRepository = notificationRepository;
        this.senders = senders;
    }

    @Override
    public Notification sendNotification(SendNotificationCommand cmd) {
        Notification notification = Notification.create(cmd.recipientId(), cmd.bookingId(),
                cmd.channel(), cmd.type(), cmd.subject(), cmd.content());
        notification = notificationRepository.save(notification);

        for (NotificationSender sender : senders) {
            if (sender.supports(cmd.channel())) {
                try {
                    sender.send(notification);
                    notification.markSent();
                } catch (Exception e) {
                    notification.markFailed();
                }
                break;
            }
        }
        return notificationRepository.save(notification);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Notification> getNotificationsByRecipient(UUID recipientId) {
        return notificationRepository.findByRecipientId(recipientId);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Notification> getPendingNotifications() {
        return notificationRepository.findByStatus(NotificationStatus.PENDING);
    }

    @Override
    public void processBookingEvent(BookingEventPayload event) {
        String content = switch (event.eventType()) {
            case "BOOKING_CREATED" -> "Your booking is confirmed for " + event.startTime();
            case "BOOKING_CANCELLED" -> "Your booking has been cancelled.";
            case "BOOKING_RESCHEDULED" -> "Your booking has been rescheduled.";
            case "BOOKING_COMPLETED" -> "Thank you for your visit! Please leave a review.";
            default -> "Booking update: " + event.eventType();
        };
        sendNotification(new SendNotificationCommand(
                event.clientId(), event.bookingId(), NotificationChannel.EMAIL,
                NotificationType.valueOf(event.eventType()), "Booking Update", content));
    }
}
