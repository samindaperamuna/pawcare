package com.pawcare.modules.auth.provider;
import com.pawcare.domain.enums.AuthProvider;
import com.pawcare.modules.auth.model.OAuth2UserInfo;
import org.springframework.stereotype.Component;
import java.util.Map;
@Component
public class GitHubUserInfoExtractor implements OAuth2UserInfoExtractor {
    @Override public String getProvider() { return "github"; }
    @Override
    public OAuth2UserInfo extract(Map<String, Object> a) {
        return OAuth2UserInfo.builder().providerId(String.valueOf(a.get("id")))
            .email((String)a.get("email"))
            .fullName((String)a.getOrDefault("name", a.get("login")))
            .avatarUrl((String)a.get("avatar_url")).provider(AuthProvider.GITHUB).build();
    }
}
