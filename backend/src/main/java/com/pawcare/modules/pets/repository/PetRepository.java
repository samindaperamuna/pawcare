package com.pawcare.modules.pets.repository;
import com.pawcare.domain.entity.Pet;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface PetRepository extends JpaRepository<Pet, UUID> {
    List<Pet> findByOwnerId(UUID ownerId);
    Optional<Pet> findByIdAndOwnerId(UUID id, UUID ownerId);
}
