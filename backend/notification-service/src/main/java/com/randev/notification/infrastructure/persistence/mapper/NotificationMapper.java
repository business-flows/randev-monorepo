package com.randev.notification.infrastructure.persistence.mapper;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.infrastructure.persistence.entity.NotificationEntity;
import org.springframework.stereotype.Component;

@Component
public class NotificationMapper {
    public Notification toDomain(NotificationEntity e) {
        return Notification.create(e.getRecipientId(), e.getBookingId(), e.getChannel(),
                e.getType(), e.getSubject(), e.getContent());
    }
    public NotificationEntity toEntity(Notification d) {
        NotificationEntity e = new NotificationEntity();
        e.setId(d.getId()); e.setRecipientId(d.getRecipientId()); e.setBookingId(d.getBookingId());
        e.setChannel(d.getChannel()); e.setType(d.getType()); e.setSubject(d.getSubject());
        e.setContent(d.getContent()); e.setStatus(d.getStatus());
        e.setCreatedAt(d.getCreatedAt()); e.setSentAt(d.getSentAt());
        return e;
    }
}
