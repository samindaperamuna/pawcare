package com.pawcare.modules.medical.dto;
import java.time.Instant;
import java.util.UUID;
public record MedicalRecordDto(UUID id, UUID petId, String vetName,
    String diagnosis, String treatment, String notes, Instant createdAt) {}
