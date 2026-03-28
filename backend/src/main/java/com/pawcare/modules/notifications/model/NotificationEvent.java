package com.pawcare.modules.notifications.model;
import lombok.Builder;
import lombok.Getter;
import java.io.Serializable;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Getter @Builder
public class NotificationEvent implements Serializable {
    @Builder.Default
    private final UUID eventId = UUID.randomUUID();
    private final NotificationEventType type;
    private final List<NotificationChannel> channels;
    private final RecipientInfo recipient;
    private final Map<String, Object> payload;
    @Builder.Default
    private final Instant createdAt = Instant.now();
    @Builder.Default
    private final int priority = 5; // 1=highest, 10=lowest
}
