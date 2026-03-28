package com.pawcare.modules.vets.repository;
import com.pawcare.domain.entity.Vet;
import com.pawcare.domain.enums.AvailabilityStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.UUID;

public interface VetRepository extends JpaRepository<Vet, UUID> {
    List<Vet> findByAvailability(AvailabilityStatus status);
    List<Vet> findBySpecialtyContainingIgnoreCase(String specialty);
}
