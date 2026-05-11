package com.randev.notification.domain.repository;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationStatus;
import java.util.*;

public interface NotificationRepository {
    Notification save(Notification n);
    Optional<Notification> findById(UUID id);
    List<Notification> findByRecipientId(UUID recipientId);
    List<Notification> findByStatus(NotificationStatus status);
}
