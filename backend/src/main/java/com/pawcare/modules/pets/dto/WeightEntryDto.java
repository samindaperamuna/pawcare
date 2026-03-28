package com.pawcare.modules.pets.dto;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.UUID;
public record WeightEntryDto(UUID id, BigDecimal weightKg, LocalDate recordedAt) {}
