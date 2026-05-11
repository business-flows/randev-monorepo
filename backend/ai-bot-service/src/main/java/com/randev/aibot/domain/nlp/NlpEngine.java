package com.randev.aibot.domain.nlp;

import com.randev.aibot.domain.model.Intent;
import java.util.*;

/**
 * Pure domain NLP engine for intent recognition and entity extraction.
 * No external dependencies — extensible for LLM integration later.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public class NlpEngine {

    private final Map<Intent, List<String>> intentKeywords = new HashMap<>();

    public NlpEngine() {
        intentKeywords.put(Intent.BOOK, List.of("book", "appointment", "schedule", "reserve", "make appointment", "i want"));
        intentKeywords.put(Intent.CANCEL, List.of("cancel", "delete", "remove", "drop", "abort"));
        intentKeywords.put(Intent.RESCHEDULE, List.of("reschedule", "move", "change", "different time", "another day"));
        intentKeywords.put(Intent.CHECK_AVAILABILITY, List.of("available", "free", "when", "what time", "slots", "opening hours"));
        intentKeywords.put(Intent.GET_BOOKINGS, List.of("my bookings", "my appointments", "schedule", "what do i have"));
        intentKeywords.put(Intent.HELP, List.of("help", "support", "how", "what can you do", "assist"));
        intentKeywords.put(Intent.GREETING, List.of("hello", "hi", "hey", "good morning", "good afternoon", "good evening"));
    }

    public Intent recognizeIntent(String message) {
        if (message == null || message.isBlank()) return Intent.UNKNOWN;
        String lower = message.toLowerCase();
        Intent bestMatch = Intent.UNKNOWN;
        int bestScore = 0;
        for (var entry : intentKeywords.entrySet()) {
            int score = 0;
            for (String keyword : entry.getValue()) {
                if (lower.contains(keyword)) score++;
            }
            if (score > bestScore) {
                bestScore = score;
                bestMatch = entry.getKey();
            }
        }
        return bestMatch;
    }

    public Map<String, String> extractEntities(String message) {
        Map<String, String> entities = new HashMap<>();
        String lower = message.toLowerCase();

        // Date extraction patterns
        if (lower.contains("tomorrow")) entities.put("date", "tomorrow");
        else if (lower.contains("today")) entities.put("date", "today");

        // Time patterns
        if (lower.matches(".*\d{1,2}\s*(am|pm).*")) {
            var m = java.util.regex.Pattern.compile("(\d{1,2})\s*(am|pm)").matcher(lower);
            if (m.find()) entities.put("time", m.group(0));
        }

        return entities;
    }
}
