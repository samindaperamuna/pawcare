package com.pawcare.modules.medical.repository;
import com.pawcare.domain.entity.MedicalRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface MedicalRepository extends JpaRepository<MedicalRecord, UUID> {
    List<MedicalRecord> findByPetIdOrderByCreatedAtDesc(UUID petId);
    Optional<MedicalRecord> findByIdAndPetId(UUID id, UUID petId);
}
