package com.pawcare.modules.vets.dto;
import java.time.Instant;
public record AvailableSlotDto(Instant startTime, Instant endTime, boolean available) {}
