package com.pawcare.modules.auth.service;

import com.pawcare.domain.entity.OAuth2Account;
import com.pawcare.domain.entity.User;
import com.pawcare.domain.enums.AuthProvider;
import com.pawcare.modules.auth.model.OAuth2UserInfo;
import com.pawcare.modules.auth.provider.OAuth2UserInfoExtractor;
import com.pawcare.modules.auth.repository.OAuth2AccountRepository;
import com.pawcare.modules.auth.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.security.oauth2.client.userinfo.DefaultOAuth2UserService;
import org.springframework.security.oauth2.client.userinfo.OAuth2UserRequest;
import org.springframework.security.oauth2.core.OAuth2AuthenticationException;
import org.springframework.security.oauth2.core.user.DefaultOAuth2User;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Slf4j
@Service
@RequiredArgsConstructor
public class OAuth2UserService extends DefaultOAuth2UserService {

    private final UserRepository userRepository;
    private final OAuth2AccountRepository oauth2AccountRepository;
    private final List<OAuth2UserInfoExtractor> extractors;

    @Override
    @Transactional
    public OAuth2User loadUser(OAuth2UserRequest request) throws OAuth2AuthenticationException {
        OAuth2User oAuth2User = super.loadUser(request);
        String registrationId = request.getClientRegistration().getRegistrationId();

        // Find the right extractor for this provider
        OAuth2UserInfo info = extractors.stream()
                .filter(e -> e.getProvider().equalsIgnoreCase(registrationId))
                .findFirst()
                .orElseThrow(() -> new OAuth2AuthenticationException(
                        "Unsupported OAuth2 provider: " + registrationId))
                .extract(oAuth2User.getAttributes());

        User user = resolveUser(info, request);

        // Attach PawCare user ID to OAuth2User attributes for the success handler
        Map<String, Object> attrs = new java.util.HashMap<>(oAuth2User.getAttributes());
        attrs.put("pawcareUserId", user.getId().toString());
        attrs.put("pawcareEmail",  user.getEmail());

        return new DefaultOAuth2User(
                oAuth2User.getAuthorities(),
                attrs,
                request.getClientRegistration()
                        .getProviderDetails()
                        .getUserInfoEndpoint()
                        .getUserNameAttributeName());
    }

    private User resolveUser(OAuth2UserInfo info, OAuth2UserRequest request) {
        // Check if this OAuth2 account is already linked
        Optional<OAuth2Account> existingAccount = oauth2AccountRepository
                .findByProviderAndProviderUserId(info.getProvider(), info.getProviderId());

        if (existingAccount.isPresent()) {
            // Update tokens
            OAuth2Account account = existingAccount.get();
            account.setAccessToken(request.getAccessToken().getTokenValue());
            oauth2AccountRepository.save(account);
            log.debug("Existing OAuth2 account found for provider={} user={}",
                    info.getProvider(), info.getProviderId());
            return account.getUser();
        }

        // Try to find user by email (account linking)
        User user = userRepository.findByEmail(info.getEmail())
                .orElseGet(() -> createNewUser(info));

        // Link this OAuth2 provider to the user
        OAuth2Account account = OAuth2Account.builder()
                .user(user)
                .provider(info.getProvider())
                .providerUserId(info.getProviderId())
                .accessToken(request.getAccessToken().getTokenValue())
                .expiresAt(request.getAccessToken().getExpiresAt())
                .build();
        oauth2AccountRepository.save(account);

        log.info("Linked OAuth2 provider={} to user={}", info.getProvider(), user.getEmail());
        return user;
    }

    private User createNewUser(OAuth2UserInfo info) {
        User user = User.builder()
                .email(info.getEmail())
                .fullName(info.getFullName())
                .avatarUrl(info.getAvatarUrl())
                .provider(info.getProvider())
                .emailVerified(true)
                .build();
        User saved = userRepository.save(user);
        log.info("Auto-registered new user via OAuth2: {}", saved.getEmail());
        return saved;
    }
}
