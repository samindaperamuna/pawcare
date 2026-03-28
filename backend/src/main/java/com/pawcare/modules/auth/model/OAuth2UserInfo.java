package com.pawcare.modules.auth.model;

import com.pawcare.domain.enums.AuthProvider;
import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class OAuth2UserInfo {
    private final String providerId;
    private final String email;
    private final String fullName;
    private final String avatarUrl;
    private final AuthProvider provider;
}
