package com.pawcare.modules.notifications.log;
import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service @RequiredArgsConstructor
public class NotificationLogService {
    private final NotificationLogRepository repo;

    public void logSuccess(NotificationEvent event, NotificationChannel channel, String address) {
        repo.save(NotificationLog.builder()
            .eventId(event.getEventId())
            .recipientId(event.getRecipient().getUserId())
            .recipientAddress(address)
            .channel(channel)
            .eventType(event.getType())
            .status(NotificationStatus.SENT)
            .build());
    }

    public void logFailure(NotificationEvent event, NotificationChannel channel, String address, String error) {
        repo.save(NotificationLog.builder()
            .eventId(event.getEventId())
            .recipientId(event.getRecipient().getUserId())
            .recipientAddress(address)
            .channel(channel)
            .eventType(event.getType())
            .status(NotificationStatus.FAILED)
            .errorMessage(error)
            .build());
    }
}
