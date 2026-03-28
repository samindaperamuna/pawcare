package com.pawcare.modules.appointments.service;

import com.pawcare.domain.entity.Appointment;
import com.pawcare.domain.entity.Pet;
import com.pawcare.domain.entity.Vet;
import com.pawcare.domain.enums.AppointmentStatus;
import com.pawcare.infrastructure.exception.BadRequestException;
import com.pawcare.infrastructure.exception.NotFoundException;
import com.pawcare.modules.appointments.dto.*;
import com.pawcare.modules.appointments.repository.AppointmentRepository;
import com.pawcare.modules.auth.repository.UserRepository;
import com.pawcare.modules.notifications.model.NotificationChannel;
import com.pawcare.modules.notifications.model.NotificationEvent;
import com.pawcare.modules.notifications.model.NotificationEventType;
import com.pawcare.modules.notifications.model.RecipientInfo;
import com.pawcare.modules.notifications.publisher.NotificationPublisher;
import com.pawcare.modules.pets.repository.PetRepository;
import com.pawcare.modules.vets.repository.VetRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AppointmentService {

    private final AppointmentRepository appointmentRepository;
    private final PetRepository petRepository;
    private final VetRepository vetRepository;
    private final UserRepository userRepository;
    private final NotificationPublisher notificationPublisher;

    @Transactional(readOnly = true)
    public List<AppointmentDto> getMyAppointments(UUID ownerId) {
        return appointmentRepository.findByOwnerIdOrderByScheduledAtDesc(ownerId)
                .stream().map(AppointmentMapper::toDto).toList();
    }

    @Transactional(readOnly = true)
    public AppointmentDto getAppointment(UUID id, UUID ownerId) {
        return AppointmentMapper.toDto(findForOwner(id, ownerId));
    }

    @Transactional
    public AppointmentDto book(BookAppointmentRequest req, UUID ownerId) {
        Pet pet = petRepository.findByIdAndOwnerId(req.petId(), ownerId)
                .orElseThrow(() -> new NotFoundException("Pet not found"));

        Vet vet = vetRepository.findById(req.vetId())
                .orElseThrow(() -> new NotFoundException("Vet not found"));

        // Check slot availability (no overlapping confirmed/pending appointments)
        Instant slotStart = req.scheduledAt();
        Instant slotEnd   = slotStart.plus(30, ChronoUnit.MINUTES);
        List<Appointment> clashing = appointmentRepository
                .findVetAppointmentsInRange(vet.getId(), slotStart, slotEnd);
        if (!clashing.isEmpty()) {
            throw new BadRequestException("This time slot is no longer available");
        }

        var owner = userRepository.findById(ownerId).orElseThrow();

        Appointment appt = Appointment.builder()
                .pet(pet).vet(vet).owner(owner)
                .scheduledAt(req.scheduledAt())
                .reason(req.reason())
                .status(AppointmentStatus.CONFIRMED)
                .build();

        Appointment saved = appointmentRepository.save(appt);

        // Notify owner via email + push (async via RabbitMQ)
        notificationPublisher.publish(NotificationEvent.builder()
                .type(NotificationEventType.APPT_CONFIRMED)
                .channels(List.of(NotificationChannel.EMAIL, NotificationChannel.PUSH))
                .recipient(RecipientInfo.fromUser(owner))
                .payload(Map.of(
                    "petName",     pet.getName(),
                    "vetName",     vet.getFullName(),
                    "scheduledAt", req.scheduledAt().toString(),
                    "reason",      req.reason() != null ? req.reason() : ""
                ))
                .build());

        return AppointmentMapper.toDto(saved);
    }

    @Transactional
    public AppointmentDto cancel(UUID id, UUID ownerId) {
        Appointment appt = findForOwner(id, ownerId);
        if (appt.getStatus() == AppointmentStatus.COMPLETED) {
            throw new BadRequestException("Cannot cancel a completed appointment");
        }
        appt.setStatus(AppointmentStatus.CANCELLED);
        Appointment saved = appointmentRepository.save(appt);

        notificationPublisher.publish(NotificationEvent.builder()
                .type(NotificationEventType.APPT_CANCELLED)
                .channels(List.of(NotificationChannel.EMAIL, NotificationChannel.PUSH))
                .recipient(RecipientInfo.fromUser(appt.getOwner()))
                .payload(Map.of("petName", appt.getPet().getName(),
                                "vetName", appt.getVet().getFullName()))
                .build());

        return AppointmentMapper.toDto(saved);
    }

    @Transactional
    public AppointmentDto complete(UUID id, String notes) {
        Appointment appt = appointmentRepository.findById(id)
                .orElseThrow(() -> new NotFoundException("Appointment not found"));
        appt.setStatus(AppointmentStatus.COMPLETED);
        appt.setNotes(notes);
        return AppointmentMapper.toDto(appointmentRepository.save(appt));
    }

    private Appointment findForOwner(UUID id, UUID ownerId) {
        return appointmentRepository.findByIdAndOwnerId(id, ownerId)
                .orElseThrow(() -> new NotFoundException("Appointment not found"));
    }
}
