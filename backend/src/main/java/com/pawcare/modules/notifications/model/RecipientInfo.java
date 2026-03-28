package com.pawcare.modules.notifications.model;
import com.pawcare.domain.entity.User;
import lombok.Builder;
import lombok.Getter;
import java.util.UUID;

@Getter @Builder
public class RecipientInfo {
    private UUID userId;
    private String email;
    private String phoneNumber;
    private String fcmToken;
    private String name;

    public static RecipientInfo fromUser(User u) {
        return RecipientInfo.builder()
            .userId(u.getId()).email(u.getEmail())
            .phoneNumber(u.getPhone()).fcmToken(u.getFcmToken())
            .name(u.getFullName()).build();
    }
}
