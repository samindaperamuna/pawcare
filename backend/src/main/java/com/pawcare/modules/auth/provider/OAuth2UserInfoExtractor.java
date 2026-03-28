package com.pawcare.modules.auth.provider;
import com.pawcare.modules.auth.model.OAuth2UserInfo;
import java.util.Map;
public interface OAuth2UserInfoExtractor {
    String getProvider();
    OAuth2UserInfo extract(Map<String, Object> attributes);
}
