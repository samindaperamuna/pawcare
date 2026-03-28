package com.pawcare.modules.pets.dto;
import com.pawcare.domain.enums.Species;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.LocalDate;

public record CreatePetRequest(
    @NotBlank String name,
    @NotNull Species species,
    String breed, String gender, LocalDate dob,
    BigDecimal weightKg, boolean neutered,
    String microchip, String insurance, String bloodType, String emoji
) {}
