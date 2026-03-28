package com.pawcare.modules.appointments.dto;
import jakarta.validation.constraints.NotNull;
import java.time.Instant;
import java.util.UUID;
public record BookAppointmentRequest(
    @NotNull UUID petId, @NotNull UUID vetId,
    @NotNull Instant scheduledAt, String reason
) {}
