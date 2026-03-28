package com.pawcare.modules.notifications.channel;

import com.pawcare.modules.notifications.log.NotificationLogService;
import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Component;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestTemplate;

import java.util.Base64;
import java.util.Map;

@Slf4j
@Component
@RequiredArgsConstructor
public class SmsChannelHandler implements NotificationChannelHandler {

    private final NotificationLogService logService;
    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${pawcare.notification.sms.twilio.account-sid}") private String accountSid;
    @Value("${pawcare.notification.sms.twilio.auth-token}")  private String authToken;
    @Value("${pawcare.notification.sms.twilio.from-number}") private String fromNumber;

    @Override
    public NotificationChannel supports() { return NotificationChannel.SMS; }

    @Override
    public void send(NotificationEvent event) {
        String to = event.getRecipient().getPhoneNumber();
        if (to == null || to.isBlank()) {
            log.debug("No phone number for recipient {}, skipping SMS", event.getRecipient().getUserId());
            return;
        }

        String body = buildSmsBody(event);
        try {
            sendViaTwilio(to, body);
            logService.logSuccess(event, NotificationChannel.SMS, to);
            log.info("SMS sent [{}] to {}", event.getType(), to);
        } catch (Exception ex) {
            log.error("Failed to send SMS [{}] to {}: {}", event.getType(), to, ex.getMessage(), ex);
            logService.logFailure(event, NotificationChannel.SMS, to, ex.getMessage());
            throw new RuntimeException("SMS send failed", ex);
        }
    }

    private void sendViaTwilio(String to, String body) {
        String url = "https://api.twilio.com/2010-04-01/Accounts/" + accountSid + "/Messages.json";
        String credentials = Base64.getEncoder().encodeToString((accountSid + ":" + authToken).getBytes());

        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(MediaType.APPLICATION_FORM_URLENCODED);
        headers.set("Authorization", "Basic " + credentials);

        MultiValueMap<String, String> form = new LinkedMultiValueMap<>();
        form.add("From", fromNumber);
        form.add("To", to);
        form.add("Body", body);

        restTemplate.exchange(url, HttpMethod.POST, new HttpEntity<>(form, headers), Map.class);
    }

    private String buildSmsBody(NotificationEvent event) {
        return switch (event.getType()) {
            case APPT_CONFIRMED -> "PawCare: Your appointment has been confirmed! 🐾 " +
                    event.getPayload().getOrDefault("scheduledAt", "");
            case APPT_REMINDER  -> "PawCare: Reminder – your pet's appointment is tomorrow! 🐾";
            case APPT_CANCELLED -> "PawCare: Your appointment has been cancelled.";
            case VACCINE_DUE    -> "PawCare: " + event.getPayload().getOrDefault("petName", "Your pet") +
                    "'s vaccination is due soon! 💉";
            case WELCOME        -> "Welcome to PawCare! 🐾 Your account is ready.";
            default             -> "PawCare: You have a new notification. Check the app for details.";
        };
    }
}
