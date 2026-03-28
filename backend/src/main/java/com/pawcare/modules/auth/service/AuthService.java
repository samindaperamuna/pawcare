package com.pawcare.modules.auth.service;

import com.pawcare.domain.entity.RefreshToken;
import com.pawcare.domain.entity.User;
import com.pawcare.domain.enums.AuthProvider;
import com.pawcare.infrastructure.exception.BadRequestException;
import com.pawcare.infrastructure.exception.UnauthorizedException;
import com.pawcare.modules.auth.model.*;
import com.pawcare.modules.auth.repository.RefreshTokenRepository;
import com.pawcare.modules.auth.repository.UserRepository;
import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import com.pawcare.modules.notifications.model.NotificationEventType;
import com.pawcare.modules.notifications.model.RecipientInfo;
import com.pawcare.modules.notifications.publisher.NotificationPublisher;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Slf4j
@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final NotificationPublisher notificationPublisher;

    @Transactional
    public TokenPair register(RegisterRequest req) {
        if (userRepository.existsByEmail(req.email())) {
            throw new BadRequestException("Email already registered");
        }

        User user = User.builder()
                .fullName(req.fullName())
                .email(req.email())
                .passwordHash(passwordEncoder.encode(req.password()))
                .phone(req.phone())
                .provider(AuthProvider.LOCAL)
                .build();

        userRepository.save(user);
        log.info("New user registered: {}", user.getEmail());

        // Fire welcome notification asynchronously
        notificationPublisher.publish(NotificationEvent.builder()
                .type(NotificationEventType.WELCOME)
                .channels(List.of(NotificationChannel.EMAIL))
                .recipient(RecipientInfo.fromUser(user))
                .payload(Map.of("name", user.getFullName()))
                .build());

        return issueTokenPair(user);
    }

    @Transactional
    public TokenPair loginSocial(User user) {
        if (user.getPasswordHash() != null) {
            throw new BadRequestException(
                "This account does not support social login. Please sign in with username and password");
        }

        return issueTokenPair(user);
    }

    @Transactional
    public TokenPair login(LoginRequest req) {
        User user = userRepository.findByEmail(req.email())
                .orElseThrow(() -> new UnauthorizedException("Invalid credentials"));

        if (user.getPasswordHash() == null) {
            throw new BadRequestException(
                "This account uses social login. Please sign in with " + user.getProvider());
        }

        if (!passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw new UnauthorizedException("Invalid credentials");
        }

        return issueTokenPair(user);
    }

    @Transactional
    public TokenPair refresh(RefreshRequest req) {
        // Validate the incoming JWT refresh token
        if (!jwtService.isValid(req.refreshToken())) {
            throw new UnauthorizedException("Invalid or expired refresh token");
        }

        UUID userId = jwtService.extractUserId(req.refreshToken());

        // Check stored refresh token record
        RefreshToken stored = refreshTokenRepository
                .findValidByUserId(userId)
                .orElseThrow(() -> new UnauthorizedException("Refresh token revoked or not found"));

        if (!stored.isValid()) {
            throw new UnauthorizedException("Refresh token expired or revoked");
        }

        // Rotate: revoke old, issue new
        stored.setRevoked(true);
        refreshTokenRepository.save(stored);

        User user = stored.getUser();
        return issueTokenPair(user);
    }

    @Transactional
    public void logout(UUID userId) {
        refreshTokenRepository.revokeAllByUserId(userId);
        log.info("User {} logged out — all refresh tokens revoked", userId);
    }

    // ── Internal helpers ──────────────────────────────────

    TokenPair issueTokenPair(User user) {
        String accessToken  = jwtService.issueAccessToken(user.getId(), user.getEmail(), "USER");
        String refreshJwt   = jwtService.issueRefreshToken(user.getId());

        // Persist refresh token record for revocation support
        RefreshToken rt = RefreshToken.builder()
                .user(user)
                .token(UUID.randomUUID())
                .expiresAt(Instant.now().plusMillis(7 * 24 * 60 * 60 * 1000L))
                .build();
        refreshTokenRepository.save(rt);

        return TokenPair.of(accessToken, refreshJwt, jwtService.getAccessExpiryMs());
    }
}
