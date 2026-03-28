package com.pawcare.modules.vets.service;

import com.pawcare.domain.entity.Appointment;
import com.pawcare.domain.entity.Vet;
import com.pawcare.domain.entity.VetSchedule;
import com.pawcare.infrastructure.exception.NotFoundException;
import com.pawcare.modules.appointments.dto.AvailableSlotDto;
import com.pawcare.modules.appointments.repository.AppointmentRepository;
import com.pawcare.modules.vets.dto.*;
import com.pawcare.modules.vets.repository.VetRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.time.*;
import java.time.temporal.ChronoUnit;
import java.util.*;

@Service @RequiredArgsConstructor
public class VetService {
    private final VetRepository vetRepository;
    private final AppointmentRepository appointmentRepository;

    @Transactional(readOnly = true)
    public List<VetDto> getAllVets(String specialty) {
        return (specialty != null
            ? vetRepository.findBySpecialtyContainingIgnoreCase(specialty)
            : vetRepository.findAll())
            .stream().map(VetMapper::toDto).toList();
    }

    @Transactional(readOnly = true)
    public VetDto getVet(UUID id) {
        return VetMapper.toDto(vetRepository.findById(id)
            .orElseThrow(() -> new NotFoundException("Vet not found")));
    }

    @Transactional(readOnly = true)
    public List<AvailableSlotDto> getAvailableSlots(UUID vetId, LocalDate date) {
        Vet vet = vetRepository.findById(vetId)
            .orElseThrow(() -> new NotFoundException("Vet not found"));

        DayOfWeek dow = date.getDayOfWeek();
        Optional<VetSchedule> schedule = vet.getSchedules().stream()
            .filter(s -> s.getDayOfWeek() == dow).findFirst();
        if (schedule.isEmpty()) return Collections.emptyList();

        VetSchedule s = schedule.get();
        Instant dayStart = date.atTime(s.getStartTime()).toInstant(ZoneOffset.UTC);
        Instant dayEnd   = date.atTime(s.getEndTime()).toInstant(ZoneOffset.UTC);

        List<Appointment> booked = appointmentRepository
            .findVetAppointmentsInRange(vetId, dayStart, dayEnd);
        Set<Instant> bookedSlots = new HashSet<>();
        booked.forEach(a -> bookedSlots.add(a.getScheduledAt().truncatedTo(ChronoUnit.MINUTES)));

        List<AvailableSlotDto> slots = new ArrayList<>();
        Instant cursor = dayStart;
        while (cursor.isBefore(dayEnd)) {
            Instant end = cursor.plus(s.getSlotDurationMinutes(), ChronoUnit.MINUTES);
            slots.add(new AvailableSlotDto(cursor, end, !bookedSlots.contains(cursor)));
            cursor = end;
        }
        return slots;
    }
}
