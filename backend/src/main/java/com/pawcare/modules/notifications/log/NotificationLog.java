package com.pawcare.modules.notifications.log;

import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEventType;
import jakarta.persistence.*;
import lombok.*;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import java.time.Instant;
import java.util.UUID;

@Entity @Table(name = "notification_log")
@EntityListeners(AuditingEntityListener.class)
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class NotificationLog {
    @Id @GeneratedValue(strategy = GenerationType.UUID)
    private UUID id;

    @Column(nullable = false) private UUID eventId;
    @Column(nullable = false) private UUID recipientId;
    @Column(nullable = false) private String recipientAddress; // email/phone/fcmToken

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private NotificationChannel channel;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private NotificationEventType eventType;

    @Enumerated(EnumType.STRING) @Column(nullable = false)
    private NotificationStatus status;

    @Column(columnDefinition = "TEXT") private String errorMessage;

    @CreatedDate @Column(nullable = false, updatable = false)
    private Instant sentAt;
}
