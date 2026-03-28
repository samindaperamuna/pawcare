package com.pawcare.modules.auth.provider;
import com.pawcare.domain.enums.AuthProvider;
import com.pawcare.modules.auth.model.OAuth2UserInfo;
import org.springframework.stereotype.Component;
import java.util.Map;
@Component
public class GoogleUserInfoExtractor implements OAuth2UserInfoExtractor {
    @Override public String getProvider() { return "google"; }
    @Override
    public OAuth2UserInfo extract(Map<String, Object> a) {
        return OAuth2UserInfo.builder().providerId((String)a.get("sub"))
            .email((String)a.get("email")).fullName((String)a.get("name"))
            .avatarUrl((String)a.get("picture")).provider(AuthProvider.GOOGLE).build();
    }
}
