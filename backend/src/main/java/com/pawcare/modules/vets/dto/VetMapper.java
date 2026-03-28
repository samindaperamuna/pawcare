package com.pawcare.modules.vets.dto;
import com.pawcare.domain.entity.Vet;
public class VetMapper {
    public static VetDto toDto(Vet v) {
        return new VetDto(v.getId(), v.getFullName(), v.getSpecialty(),
            v.getExperienceYears(), v.getRating(), v.getAvailability(),
            v.getPhotoEmoji(), v.getBio());
    }
}
