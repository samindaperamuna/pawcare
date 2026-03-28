package com.pawcare.modules.auth.model;

import lombok.Builder;
import lombok.Getter;

@Getter @Builder
public class TokenPair {
    private final String accessToken;
    private final String refreshToken;
    private final long expiresIn;
    private final String tokenType;

    public static TokenPair of(String accessToken, String refreshToken, long expiresInMs) {
        return TokenPair.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .expiresIn(expiresInMs / 1000)
                .tokenType("Bearer")
                .build();
    }
}
