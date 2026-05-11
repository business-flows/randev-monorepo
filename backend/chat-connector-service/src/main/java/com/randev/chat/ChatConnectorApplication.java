package com.randev.chat;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the Chat Connector Service.
 * Adapts WhatsApp, Messenger, and Telegram messages to internal format.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication(scanBasePackages = "com.randev.chat")
public class ChatConnectorApplication {
    public static void main(String[] args) { SpringApplication.run(ChatConnectorApplication.class, args); }
}
