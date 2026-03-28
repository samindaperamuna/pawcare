package com.pawcare.modules.medical.dto;
import com.pawcare.domain.entity.MedicalRecord;
public class MedicalRecordMapper {
    public static MedicalRecordDto toDto(MedicalRecord r) {
        return new MedicalRecordDto(r.getId(), r.getPet().getId(),
            r.getVet().getFullName(), r.getDiagnosis(), r.getTreatment(),
            r.getNotes(), r.getCreatedAt());
    }
}
