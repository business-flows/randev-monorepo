package com.randev.notification.domain.model;

import java.util.UUID;

/**
 * Template for notifications with variable placeholders.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record NotificationTemplate(UUID id, NotificationChannel channel, NotificationType type,
                                    String templateCode, String subjectTemplate,
                                    String bodyTemplate, String language) {
    public String render(String... keyValues) {
        String result = bodyTemplate;
        for (int i = 0; i < keyValues.length; i += 2) {
            result = result.replace("{{" + keyValues[i] + "}}", keyValues[i + 1]);
        }
        return result;
    }
}
