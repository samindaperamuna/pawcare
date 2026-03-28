package com.pawcare.modules.medical.service;

import com.pawcare.domain.entity.*;
import com.pawcare.infrastructure.exception.NotFoundException;
import com.pawcare.modules.medical.dto.*;
import com.pawcare.modules.medical.repository.MedicalRepository;
import com.pawcare.modules.notifications.model.*;
import com.pawcare.modules.notifications.publisher.NotificationPublisher;
import com.pawcare.modules.pets.repository.PetRepository;
import com.pawcare.modules.vets.repository.VetRepository;
import com.pawcare.modules.appointments.repository.AppointmentRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.*;

@Service @RequiredArgsConstructor
public class MedicalService {
    private final MedicalRepository medicalRepository;
    private final PetRepository petRepository;
    private final VetRepository vetRepository;
    private final AppointmentRepository appointmentRepository;
    private final NotificationPublisher notificationPublisher;

    @Transactional(readOnly = true)
    public List<MedicalRecordDto> getForPet(UUID petId) {
        return medicalRepository.findByPetIdOrderByCreatedAtDesc(petId)
            .stream().map(MedicalRecordMapper::toDto).toList();
    }

    @Transactional(readOnly = true)
    public MedicalRecordDto getOne(UUID petId, UUID recordId) {
        return MedicalRecordMapper.toDto(medicalRepository.findByIdAndPetId(recordId, petId)
            .orElseThrow(() -> new NotFoundException("Medical record not found")));
    }

    @Transactional
    public MedicalRecordDto create(UUID petId, CreateMedicalRecordRequest req) {
        Pet pet = petRepository.findById(petId).orElseThrow(() -> new NotFoundException("Pet not found"));
        Vet vet = vetRepository.findById(req.vetId()).orElseThrow(() -> new NotFoundException("Vet not found"));
        Appointment appt = req.appointmentId() != null
            ? appointmentRepository.findById(req.appointmentId()).orElse(null) : null;

        MedicalRecord record = MedicalRecord.builder()
            .pet(pet).vet(vet).appointment(appt)
            .diagnosis(req.diagnosis()).treatment(req.treatment()).notes(req.notes()).build();
        MedicalRecord saved = medicalRepository.save(record);

        notificationPublisher.publish(NotificationEvent.builder()
            .type(NotificationEventType.MEDICAL_RECORD_ADDED)
            .channels(List.of(NotificationChannel.EMAIL, NotificationChannel.PUSH))
            .recipient(RecipientInfo.fromUser(pet.getOwner()))
            .payload(Map.of("petName", pet.getName(), "vetName", vet.getFullName(), "diagnosis", req.diagnosis()))
            .build());

        return MedicalRecordMapper.toDto(saved);
    }
}
