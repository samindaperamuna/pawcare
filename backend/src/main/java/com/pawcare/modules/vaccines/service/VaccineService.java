package com.pawcare.modules.vaccines.service;

import com.pawcare.domain.entity.Pet;
import com.pawcare.domain.entity.VaccineRecord;
import com.pawcare.infrastructure.exception.NotFoundException;
import com.pawcare.modules.notifications.model.*;
import com.pawcare.modules.notifications.publisher.NotificationPublisher;
import com.pawcare.modules.pets.repository.PetRepository;
import com.pawcare.modules.vaccines.dto.*;
import com.pawcare.modules.vaccines.repository.VaccineRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDate;
import java.util.*;

@Service @RequiredArgsConstructor
public class VaccineService {
    private final VaccineRepository vaccineRepository;
    private final PetRepository petRepository;
    private final NotificationPublisher notificationPublisher;

    @Transactional(readOnly = true)
    public List<VaccineDto> getForPet(UUID petId) {
        return vaccineRepository.findByPetId(petId).stream().map(VaccineMapper::toDto).toList();
    }

    @Transactional
    public VaccineDto create(UUID petId, CreateVaccineRequest req, UUID ownerId) {
        Pet pet = petRepository.findByIdAndOwnerId(petId, ownerId)
            .orElseThrow(() -> new NotFoundException("Pet not found"));
        VaccineRecord vr = VaccineRecord.builder()
            .pet(pet).vaccineName(req.vaccineName())
            .givenDate(req.givenDate()).dueDate(req.dueDate())
            .status(req.status()).build();
        return VaccineMapper.toDto(vaccineRepository.save(vr));
    }

    @Transactional
    public VaccineDto update(UUID vaccineId, CreateVaccineRequest req) {
        VaccineRecord vr = vaccineRepository.findById(vaccineId)
            .orElseThrow(() -> new NotFoundException("Vaccine record not found"));
        if (req.givenDate() != null) vr.setGivenDate(req.givenDate());
        if (req.dueDate()   != null) vr.setDueDate(req.dueDate());
        if (req.status()    != null) vr.setStatus(req.status());
        return VaccineMapper.toDto(vaccineRepository.save(vr));
    }

    // Runs every day at 8AM — sends vaccine due-soon reminders
    @Scheduled(cron = "0 0 8 * * *")
    @Transactional(readOnly = true)
    public void sendVaccineReminders() {
        LocalDate today = LocalDate.now();
        LocalDate in7days = today.plusDays(7);
        vaccineRepository.findDueSoon(today, in7days).forEach(vr -> {
            var owner = vr.getPet().getOwner();
            notificationPublisher.publish(NotificationEvent.builder()
                .type(NotificationEventType.VACCINE_DUE)
                .channels(List.of(NotificationChannel.EMAIL, NotificationChannel.PUSH))
                .recipient(RecipientInfo.fromUser(owner))
                .payload(Map.of("petName", vr.getPet().getName(),
                                "vaccineName", vr.getVaccineName(),
                                "dueDate", vr.getDueDate().toString()))
                .build());
        });
    }
}
