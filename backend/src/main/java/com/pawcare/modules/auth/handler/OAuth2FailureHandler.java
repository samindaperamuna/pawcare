package com.pawcare.modules.auth.handler;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.core.AuthenticationException;
import org.springframework.security.web.authentication.SimpleUrlAuthenticationFailureHandler;
import org.springframework.stereotype.Component;
import org.springframework.web.util.UriComponentsBuilder;
import java.io.IOException;

@Slf4j
@Component
public class OAuth2FailureHandler extends SimpleUrlAuthenticationFailureHandler {
    @Value("${pawcare.oauth2.redirect-uri}") private String redirectUri;

    @Override
    public void onAuthenticationFailure(HttpServletRequest req, HttpServletResponse res,
                                        AuthenticationException ex) throws IOException {
        log.warn("OAuth2 authentication failed: {}", ex.getMessage());
        String target = UriComponentsBuilder.fromUriString(redirectUri)
            .queryParam("error", "oauth2_failure")
            .queryParam("message", ex.getMessage())
            .build().toUriString();
        getRedirectStrategy().sendRedirect(req, res, target);
    }
}
