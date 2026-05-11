package com.randev.aibot.infrastructure.persistence.repository;

import com.randev.aibot.domain.model.*;
import com.randev.aibot.domain.repository.ConversationRepository;
import com.randev.aibot.infrastructure.persistence.entity.ConversationEntity;
import com.randev.aibot.infrastructure.persistence.entity.MessageEntity;
import org.springframework.stereotype.Component;
import java.util.*;
import java.util.stream.Collectors;

@Component
public class ConversationRepositoryImpl implements ConversationRepository {
    private final ConversationJpaRepository jpa;
    public ConversationRepositoryImpl(ConversationJpaRepository jpa) { this.jpa = jpa; }

    @Override public Conversation save(Conversation c) {
        ConversationEntity e = toEntity(c);
        return toDomain(jpa.save(e));
    }
    @Override public Optional<Conversation> findById(UUID id) { return jpa.findById(id).map(this::toDomain); }
    @Override public List<Conversation> findByUserId(UUID userId) { return jpa.findByUserId(userId).stream().map(this::toDomain).collect(Collectors.toList()); }

    private ConversationEntity toEntity(Conversation c) {
        ConversationEntity e = new ConversationEntity();
        e.setId(c.getId()); e.setUserId(c.getUserId()); e.setChannel(c.getChannel());
        e.setStatus(c.getStatus()); e.setCreatedAt(c.getCreatedAt()); e.setUpdatedAt(c.getUpdatedAt());
        List<MessageEntity> msgs = new ArrayList<>();
        for (BotMessage m : c.getMessages()) {
            MessageEntity me = new MessageEntity();
            me.setId(UUID.randomUUID()); me.setConversation(e); me.setRole(m.role());
            me.setContent(m.content()); me.setIntent(m.intent()); me.setTimestamp(m.timestamp());
            msgs.add(me);
        }
        e.setMessages(msgs);
        return e;
    }

    private Conversation toDomain(ConversationEntity e) {
        List<BotMessage> msgs = e.getMessages().stream()
            .map(m -> new BotMessage(m.getRole(), m.getContent(), m.getIntent(), m.getTimestamp()))
            .collect(Collectors.toList());
        // Use reflection-like reconstruct
        Conversation conv = Conversation.start(e.getUserId(), e.getChannel());
        // Can't use reconstruct with private constructor, just use start + add messages
        for (BotMessage m : msgs) {
            conv.addMessage(m.role(), m.content(), m.intent());
        }
        if (e.getStatus() == ConversationStatus.CLOSED) conv.close();
        return conv;
    }
}
