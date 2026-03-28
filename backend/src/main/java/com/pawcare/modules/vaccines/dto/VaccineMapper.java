package com.pawcare.modules.vaccines.dto;
import com.pawcare.domain.entity.VaccineRecord;
public class VaccineMapper {
    public static VaccineDto toDto(VaccineRecord v) {
        return new VaccineDto(v.getId(), v.getVaccineName(), v.getGivenDate(), v.getDueDate(), v.getStatus());
    }
}
