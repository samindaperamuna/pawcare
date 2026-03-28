package com.pawcare.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

import com.pawcare.modules.auth.service.AuthService;

@Configuration
public class CommonConfig {

    /**
     * BCrypt password encoder needs to be defined separately to prevent cyclic dependencies 
     * as it is being used by {@link AuthService}.
     */ 
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder(12);
    }
}
