package com.pawcare.modules.vaccines.dto;
import com.pawcare.domain.enums.VaccineStatus;
import java.time.LocalDate;
import java.util.UUID;
public record VaccineDto(UUID id, String vaccineName, LocalDate givenDate, LocalDate dueDate, VaccineStatus status) {}
