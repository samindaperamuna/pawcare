package com.pawcare.modules.appointments.dto;
import com.pawcare.domain.enums.AppointmentStatus;
import java.time.Instant;
import java.util.UUID;
public record AppointmentDto(UUID id, UUID petId, String petName, String petEmoji,
    UUID vetId, String vetName, Instant scheduledAt,
    String reason, AppointmentStatus status, String notes) {}
