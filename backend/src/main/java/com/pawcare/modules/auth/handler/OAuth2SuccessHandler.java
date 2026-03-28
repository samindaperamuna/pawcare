package com.pawcare.modules.auth.handler;

import com.pawcare.modules.auth.repository.UserRepository;
import com.pawcare.modules.auth.service.AuthService;
import com.pawcare.modules.auth.service.JwtService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.Authentication;
import org.springframework.security.oauth2.core.user.OAuth2User;
import org.springframework.security.web.authentication.SimpleUrlAuthenticationSuccessHandler;
import org.springframework.stereotype.Component;
import org.springframework.web.util.UriComponentsBuilder;

import java.io.IOException;
import java.util.UUID;

@Slf4j
@Component
@RequiredArgsConstructor
public class OAuth2SuccessHandler extends SimpleUrlAuthenticationSuccessHandler {

    private final JwtService jwtService;
    private final AuthService authService;
    private final UserRepository userRepository;

    @Value("${pawcare.oauth2.redirect-uri}")
    private String redirectUri;

    @Override
    public void onAuthenticationSuccess(HttpServletRequest request,
                                        HttpServletResponse response,
                                        Authentication authentication) throws IOException {
        OAuth2User oAuth2User = (OAuth2User) authentication.getPrincipal();
        String userIdStr = (String) oAuth2User.getAttributes().get("pawcareUserId");
        String email     = (String) oAuth2User.getAttributes().get("pawcareEmail");

        UUID userId = UUID.fromString(userIdStr);

        // Issue PawCare JWT pair
        var user = userRepository.findById(userId).orElseThrow();
        var tokenPair = authService.loginSocial(user);

        // Redirect to Flutter deep link with tokens
        String targetUrl = UriComponentsBuilder.fromUriString(redirectUri)
                .queryParam("access_token",  tokenPair.getAccessToken())
                .queryParam("refresh_token", tokenPair.getRefreshToken())
                .queryParam("expires_in",    tokenPair.getExpiresIn())
                .build().toUriString();

        log.info("OAuth2 success for user={}, redirecting", email);
        getRedirectStrategy().sendRedirect(request, response, targetUrl);
    }
}
