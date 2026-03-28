package com.pawcare.modules.vets.dto;
import com.pawcare.domain.enums.AvailabilityStatus;
import java.math.BigDecimal;
import java.util.UUID;
public record VetDto(UUID id, String fullName, String specialty,
    int experienceYears, BigDecimal rating, AvailabilityStatus availability,
    String photoEmoji, String bio) {}
