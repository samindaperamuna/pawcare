package com.pawcare.modules.pets.service;

import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.pawcare.domain.entity.Pet;
import com.pawcare.domain.entity.User;
import com.pawcare.domain.entity.WeightEntry;
import com.pawcare.infrastructure.exception.NotFoundException;
import com.pawcare.modules.auth.repository.UserRepository;
import com.pawcare.modules.pets.dto.AddWeightRequest;
import com.pawcare.modules.pets.dto.CreatePetRequest;
import com.pawcare.modules.pets.dto.PetDetailDto;
import com.pawcare.modules.pets.dto.PetMapper;
import com.pawcare.modules.pets.dto.PetSummaryDto;
import com.pawcare.modules.pets.dto.UpdatePetRequest;
import com.pawcare.modules.pets.dto.WeightEntryDto;
import com.pawcare.modules.pets.dto.WeightEntryMapper;
import com.pawcare.modules.pets.repository.PetRepository;
import com.pawcare.modules.pets.repository.WeightEntryRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class PetService {

    private final PetRepository petRepository;
    private final UserRepository userRepository;
    private final WeightEntryRepository weightEntryRepository;

    @Transactional(readOnly = true)
    public List<PetSummaryDto> getMyPets(UUID ownerId) {
        return petRepository.findByOwnerId(ownerId)
                .stream().map(PetMapper::toSummary).toList();
    }

    @Transactional(readOnly = true)
    public PetDetailDto getPet(UUID petId, UUID requesterId) {
        Pet pet = findPetForOwner(petId, requesterId);
        return PetMapper.toDetail(pet);
    }

    @Transactional
    public PetDetailDto createPet(CreatePetRequest req, UUID ownerId) {
        User owner = userRepository.findById(ownerId)
                .orElseThrow(() -> new NotFoundException("User not found"));

        Pet pet = Pet.builder()
                .owner(owner)
                .name(req.name())
                .species(req.species())
                .breed(req.breed())
                .gender(req.gender())
                .dob(req.dob())
                .weightKg(req.weightKg())
                .neutered(req.neutered())
                .microchip(req.microchip())
                .insurance(req.insurance())
                .bloodType(req.bloodType())
                .emoji(req.emoji())
                .build();

        return PetMapper.toDetail(petRepository.save(pet));
    }

    @Transactional
    public PetDetailDto updatePet(UUID petId, UpdatePetRequest req, UUID requesterId) {
        Pet pet = findPetForOwner(petId, requesterId);
        if (req.name()      != null) pet.setName(req.name());
        if (req.breed()     != null) pet.setBreed(req.breed());
        if (req.weightKg()  != null) pet.setWeightKg(req.weightKg());
        if (req.neutered()  != null) pet.setNeutered(req.neutered());
        if (req.insurance() != null) pet.setInsurance(req.insurance());
        return PetMapper.toDetail(petRepository.save(pet));
    }

    @Transactional
    public void deletePet(UUID petId, UUID requesterId) {
        Pet pet = findPetForOwner(petId, requesterId);
        petRepository.delete(pet); // triggers @SQLDelete soft-delete
    }

    @Transactional
    public WeightEntryDto addWeight(UUID petId, AddWeightRequest req, UUID requesterId) {
        Pet pet = findPetForOwner(petId, requesterId);
        WeightEntry entry = WeightEntry.builder()
                .pet(pet)
                .weightKg(req.weightKg())
                .recordedAt(req.recordedAt())
                .build();
        pet.setWeightKg(req.weightKg()); // update current weight
        petRepository.save(pet);
        return WeightEntryMapper.toDto(weightEntryRepository.save(entry));
    }

    @Transactional(readOnly = true)
    public List<WeightEntryDto> getWeightHistory(UUID petId, UUID requesterId) {
        findPetForOwner(petId, requesterId);
        return weightEntryRepository.findByPetIdOrderByRecordedAtDesc(petId)
                .stream().map(WeightEntryMapper::toDto).toList();
    }

    private Pet findPetForOwner(UUID petId, UUID ownerId) {
        return petRepository.findByIdAndOwnerId(petId, ownerId)
                .orElseThrow(() -> new NotFoundException("Pet not found"));
    }
}
