package com.pawcare.modules.vaccines.dto;
import com.pawcare.domain.enums.VaccineStatus;
import jakarta.validation.constraints.NotBlank;
import java.time.LocalDate;
public record CreateVaccineRequest(@NotBlank String vaccineName, LocalDate givenDate, LocalDate dueDate, VaccineStatus status) {}
