package com.randev.aibot.domain.repository;

import com.randev.aibot.domain.model.Conversation;
import java.util.*;

public interface ConversationRepository {
    Conversation save(Conversation c);
    Optional<Conversation> findById(UUID id);
    List<Conversation> findByUserId(UUID userId);
}
