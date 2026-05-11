package com.randev.notification.infrastructure.persistence.repository;

import com.randev.notification.infrastructure.persistence.entity.NotificationEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.*;

@Repository
public interface NotificationJpaRepository extends JpaRepository<NotificationEntity, UUID> {
    List<NotificationEntity> findByRecipientId(UUID recipientId);
    List<NotificationEntity> findByStatus(com.randev.notification.domain.model.NotificationStatus status);
}
