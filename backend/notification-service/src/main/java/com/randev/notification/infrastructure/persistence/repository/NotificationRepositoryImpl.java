package com.randev.notification.infrastructure.persistence.repository;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationStatus;
import com.randev.notification.domain.repository.NotificationRepository;
import com.randev.notification.infrastructure.persistence.mapper.NotificationMapper;
import org.springframework.stereotype.Component;
import java.util.*;
import java.util.stream.Collectors;

@Component
public class NotificationRepositoryImpl implements NotificationRepository {
    private final NotificationJpaRepository jpa;
    private final NotificationMapper mapper;
    public NotificationRepositoryImpl(NotificationJpaRepository jpa, NotificationMapper mapper) { this.jpa = jpa; this.mapper = mapper; }
    @Override public Notification save(Notification n) { return mapper.toDomain(jpa.save(mapper.toEntity(n))); }
    @Override public Optional<Notification> findById(UUID id) { return jpa.findById(id).map(mapper::toDomain); }
    @Override public List<Notification> findByRecipientId(UUID rid) { return jpa.findByRecipientId(rid).stream().map(mapper::toDomain).collect(Collectors.toList()); }
    @Override public List<Notification> findByStatus(NotificationStatus s) { return jpa.findByStatus(s).stream().map(mapper::toDomain).collect(Collectors.toList()); }
}
