package com.pawcare.modules.vaccines.repository;
import com.pawcare.domain.entity.VaccineRecord;
import com.pawcare.domain.enums.VaccineStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

public interface VaccineRepository extends JpaRepository<VaccineRecord, UUID> {
    List<VaccineRecord> findByPetId(UUID petId);
    List<VaccineRecord> findByPetIdAndStatus(UUID petId, VaccineStatus status);

    @Query("SELECT v FROM VaccineRecord v WHERE v.dueDate BETWEEN :from AND :to AND v.status = 'UPCOMING'")
    List<VaccineRecord> findDueSoon(LocalDate from, LocalDate to);
}
