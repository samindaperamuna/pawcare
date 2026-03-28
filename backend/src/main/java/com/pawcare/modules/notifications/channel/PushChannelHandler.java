package com.pawcare.modules.notifications.channel;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.pawcare.modules.notifications.log.NotificationLogService;
import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.*;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestTemplate;
import java.util.Map;

@Slf4j
@Component
@RequiredArgsConstructor
public class PushChannelHandler implements NotificationChannelHandler {

    private final NotificationLogService logService;
    private final ObjectMapper objectMapper;
    private final RestTemplate restTemplate = new RestTemplate();

    @Value("${pawcare.notification.push.fcm.credentials-path}")
    private String fcmCredentialsPath;

    private static final String FCM_URL = "https://fcm.googleapis.com/v1/projects/pawcare/messages:send";

    @Override
    public NotificationChannel supports() { return NotificationChannel.PUSH; }

    @Override
    public void send(NotificationEvent event) {
        String fcmToken = event.getRecipient().getFcmToken();
        if (fcmToken == null || fcmToken.isBlank()) {
            log.debug("No FCM token for recipient {}, skipping push", event.getRecipient().getUserId());
            return;
        }

        try {
            Map<String, Object> title = buildTitle(event);
            Map<String, Object> payload = Map.of(
                "message", Map.of(
                    "token", fcmToken,
                    "notification", Map.of(
                        "title", title.get("title"),
                        "body",  title.get("body")
                    ),
                    "data", Map.of(
                        "eventType", event.getType().name(),
                        "eventId",   event.getEventId().toString()
                    )
                )
            );

            // NOTE: In production, use Firebase Admin SDK with service account for auth
            // This is a simplified HTTP v1 API call
            HttpHeaders headers = new HttpHeaders();
            headers.setContentType(MediaType.APPLICATION_JSON);
            headers.setBearerAuth("FCM_ACCESS_TOKEN"); // replace with Admin SDK token

            restTemplate.exchange(FCM_URL, HttpMethod.POST,
                new HttpEntity<>(objectMapper.writeValueAsString(payload), headers), Map.class);

            logService.logSuccess(event, NotificationChannel.PUSH, fcmToken);
            log.info("Push sent [{}] to token={}...", event.getType(), fcmToken.substring(0, 8));

        } catch (Exception ex) {
            log.error("Failed to send push [{}]: {}", event.getType(), ex.getMessage(), ex);
            logService.logFailure(event, NotificationChannel.PUSH, fcmToken, ex.getMessage());
            throw new RuntimeException("Push send failed", ex);
        }
    }

    private Map<String, Object> buildTitle(NotificationEvent event) {
        return switch (event.getType()) {
            case APPT_CONFIRMED -> Map.of("title", "Appointment Confirmed 🐾",
                "body", "Your appointment has been booked successfully!");
            case APPT_REMINDER  -> Map.of("title", "Appointment Tomorrow ⏰",
                "body", "Don't forget your pet's appointment tomorrow!");
            case APPT_CANCELLED -> Map.of("title", "Appointment Cancelled",
                "body", "Your appointment has been cancelled.");
            case VACCINE_DUE    -> Map.of("title", "Vaccination Due 💉",
                "body", event.getPayload().getOrDefault("petName", "Your pet") + "'s vaccination is due soon.");
            case WELCOME        -> Map.of("title", "Welcome to PawCare! 🐾",
                "body", "Your account is ready. Add your first pet to get started!");
            default             -> Map.of("title", "PawCare",
                "body", "You have a new notification.");
        };
    }
}
