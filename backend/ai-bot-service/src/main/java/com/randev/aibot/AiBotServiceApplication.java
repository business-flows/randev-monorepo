package com.randev.aibot;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * Entry point for the AI Bot Service.
 * NLP-powered conversational booking assistant.
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootApplication(scanBasePackages = "com.randev.aibot")
public class AiBotServiceApplication {
    public static void main(String[] args) { SpringApplication.run(AiBotServiceApplication.class, args); }
}
