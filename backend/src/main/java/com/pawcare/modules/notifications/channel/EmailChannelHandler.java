package com.pawcare.modules.notifications.channel;

import com.pawcare.modules.notifications.log.NotificationLogService;
import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import jakarta.mail.internet.MimeMessage;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.MimeMessageHelper;
import org.springframework.stereotype.Component;
import org.thymeleaf.TemplateEngine;
import org.thymeleaf.context.Context;

import java.util.Map;

@Slf4j
@Component
@RequiredArgsConstructor
public class EmailChannelHandler implements NotificationChannelHandler {

    private final JavaMailSender mailSender;
    private final TemplateEngine templateEngine;
    private final NotificationLogService logService;

    @Value("${pawcare.notification.email.from}")
    private String fromAddress;

    @Override
    public NotificationChannel supports() { return NotificationChannel.EMAIL; }

    @Override
    public void send(NotificationEvent event) {
        String to = event.getRecipient().getEmail();
        if (to == null || to.isBlank()) {
            log.warn("No email address for recipient {}", event.getRecipient().getUserId());
            return;
        }

        try {
            String template = resolveTemplate(event);
            String subject  = resolveSubject(event);
            String html     = renderTemplate(template, event.getPayload());

            MimeMessage message = mailSender.createMimeMessage();
            MimeMessageHelper helper = new MimeMessageHelper(message, true, "UTF-8");
            helper.setFrom(fromAddress);
            helper.setTo(to);
            helper.setSubject(subject);
            helper.setText(html, true);

            mailSender.send(message);
            logService.logSuccess(event, NotificationChannel.EMAIL, to);
            log.info("Email sent [{}] to {}", event.getType(), to);

        } catch (Exception ex) {
            log.error("Failed to send email [{}] to {}: {}", event.getType(), to, ex.getMessage(), ex);
            logService.logFailure(event, NotificationChannel.EMAIL, to, ex.getMessage());
            throw new RuntimeException("Email send failed", ex); // triggers RabbitMQ retry
        }
    }

    private String resolveTemplate(NotificationEvent event) {
        return switch (event.getType()) {
            case APPT_CONFIRMED      -> "email/appt-confirmation";
            case APPT_REMINDER       -> "email/appt-reminder";
            case APPT_CANCELLED      -> "email/appt-cancelled";
            case VACCINE_DUE         -> "email/vaccine-due";
            case WELCOME             -> "email/welcome";
            case PASSWORD_RESET      -> "email/password-reset";
            case MEDICAL_RECORD_ADDED -> "email/medical-record";
        };
    }

    private String resolveSubject(NotificationEvent event) {
        return switch (event.getType()) {
            case APPT_CONFIRMED      -> "🐾 Appointment Confirmed – PawCare";
            case APPT_REMINDER       -> "⏰ Appointment Reminder – PawCare";
            case APPT_CANCELLED      -> "Appointment Cancelled – PawCare";
            case VACCINE_DUE         -> "💉 Vaccination Due Soon – PawCare";
            case WELCOME             -> "Welcome to PawCare! 🐾";
            case PASSWORD_RESET      -> "Reset your PawCare password";
            case MEDICAL_RECORD_ADDED -> "📋 New Medical Record Added – PawCare";
        };
    }

    private String renderTemplate(String templateName, Map<String, Object> payload) {
        Context ctx = new Context();
        if (payload != null) payload.forEach(ctx::setVariable);
        return templateEngine.process(templateName, ctx);
    }
}
