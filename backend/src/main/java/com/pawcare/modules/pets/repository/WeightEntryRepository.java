package com.pawcare.modules.pets.repository;
import com.pawcare.domain.entity.WeightEntry;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.UUID;

public interface WeightEntryRepository extends JpaRepository<WeightEntry, UUID> {
    List<WeightEntry> findByPetIdOrderByRecordedAtDesc(UUID petId);
}
