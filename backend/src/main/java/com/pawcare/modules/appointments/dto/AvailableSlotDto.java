package com.pawcare.modules.appointments.dto;

import java.time.Instant;

public record AvailableSlotDto(Instant startTime, Instant endTime, boolean available) {
}
