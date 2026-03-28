package com.pawcare.modules.auth.provider;
import com.pawcare.domain.enums.AuthProvider;
import com.pawcare.modules.auth.model.OAuth2UserInfo;
import org.springframework.stereotype.Component;
import java.util.Map;
@Component
public class FacebookUserInfoExtractor implements OAuth2UserInfoExtractor {
    @Override public String getProvider() { return "facebook"; }
    @Override @SuppressWarnings("unchecked")
    public OAuth2UserInfo extract(Map<String, Object> a) {
        Map<String,Object> pic  = (Map<String,Object>)a.getOrDefault("picture",Map.of());
        Map<String,Object> data = (Map<String,Object>)pic.getOrDefault("data",Map.of());
        return OAuth2UserInfo.builder().providerId((String)a.get("id"))
            .email((String)a.get("email")).fullName((String)a.get("name"))
            .avatarUrl((String)data.get("url")).provider(AuthProvider.FACEBOOK).build();
    }
}
