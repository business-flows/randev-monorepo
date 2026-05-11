package com.randev.notification.infrastructure.sender;

import com.randev.notification.domain.model.Notification;
import com.randev.notification.domain.model.NotificationChannel;
import com.randev.notification.domain.port.NotificationSender;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Component;

@Component
public class EmailNotificationSender implements NotificationSender {
    private static final Logger log = LoggerFactory.getLogger(EmailNotificationSender.class);
    private final JavaMailSender mailSender;
    public EmailNotificationSender(JavaMailSender mailSender) { this.mailSender = mailSender; }
    @Override public boolean supports(NotificationChannel channel) { return channel == NotificationChannel.EMAIL; }
    @Override public void send(Notification n) {
        SimpleMailMessage msg = new SimpleMailMessage();
        msg.setTo("user@example.com"); msg.setSubject(n.getSubject()); msg.setText(n.getContent());
        log.info("Sending email: {} - {}", n.getSubject(), n.getContent());
        // mailSender.send(msg); // Disabled for demo
    }
}
