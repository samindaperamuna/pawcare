package com.pawcare.modules.medical.dto;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.util.UUID;
public record CreateMedicalRecordRequest(@NotNull UUID vetId, UUID appointmentId,
    @NotBlank String diagnosis, String treatment, String notes) {}
