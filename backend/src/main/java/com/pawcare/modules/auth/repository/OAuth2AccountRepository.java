package com.pawcare.modules.auth.repository;
import com.pawcare.domain.entity.OAuth2Account;
import com.pawcare.domain.enums.AuthProvider;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface OAuth2AccountRepository extends JpaRepository<OAuth2Account, UUID> {
    Optional<OAuth2Account> findByProviderAndProviderUserId(AuthProvider provider, String providerUserId);
}
