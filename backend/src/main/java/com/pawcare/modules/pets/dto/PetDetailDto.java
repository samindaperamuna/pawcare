package com.pawcare.modules.pets.dto;
import com.pawcare.domain.enums.Species;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;
public record PetDetailDto(UUID id, String name, Species species, String breed,
    String gender, LocalDate dob, BigDecimal weightKg, boolean neutered,
    String microchip, String insurance, String bloodType, String emoji, UUID ownerId) {}
