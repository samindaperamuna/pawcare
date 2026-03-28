package com.pawcare.modules.pets.dto;
import com.pawcare.domain.entity.Pet;

public class PetMapper {
    public static PetSummaryDto toSummary(Pet p) {
        return new PetSummaryDto(p.getId(), p.getName(), p.getSpecies(),
            p.getBreed(), p.getGender(), p.getWeightKg(), p.getEmoji());
    }
    public static PetDetailDto toDetail(Pet p) {
        return new PetDetailDto(p.getId(), p.getName(), p.getSpecies(), p.getBreed(),
            p.getGender(), p.getDob(), p.getWeightKg(), p.isNeutered(),
            p.getMicrochip(), p.getInsurance(), p.getBloodType(), p.getEmoji(),
            p.getOwner().getId());
    }
}
