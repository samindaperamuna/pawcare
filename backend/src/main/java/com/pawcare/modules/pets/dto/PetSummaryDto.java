package com.pawcare.modules.pets.dto;
import com.pawcare.domain.enums.Species;
import java.math.BigDecimal;
import java.util.UUID;
public record PetSummaryDto(UUID id, String name, Species species, String breed,
    String gender, BigDecimal weightKg, String emoji) {}
