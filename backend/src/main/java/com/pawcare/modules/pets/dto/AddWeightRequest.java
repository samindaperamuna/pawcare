package com.pawcare.modules.pets.dto;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.LocalDate;
public record AddWeightRequest(@NotNull BigDecimal weightKg, @NotNull LocalDate recordedAt) {}
