package com.pawcare.modules.pets.dto;
import com.pawcare.domain.entity.WeightEntry;
public class WeightEntryMapper {
    public static WeightEntryDto toDto(WeightEntry e) {
        return new WeightEntryDto(e.getId(), e.getWeightKg(), e.getRecordedAt());
    }
}
