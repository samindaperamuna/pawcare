package com.pawcare.modules.pets.dto;
import java.math.BigDecimal;
public record UpdatePetRequest(
    String name, String breed, BigDecimal weightKg,
    Boolean neutered, String insurance
) {}
