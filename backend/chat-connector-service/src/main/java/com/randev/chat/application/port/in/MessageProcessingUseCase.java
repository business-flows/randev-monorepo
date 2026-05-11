package com.randev.chat.application.port.in;

import com.randev.chat.domain.model.PlatformMessage;

public interface MessageProcessingUseCase {
    String processIncomingMessage(PlatformMessage message);
}
