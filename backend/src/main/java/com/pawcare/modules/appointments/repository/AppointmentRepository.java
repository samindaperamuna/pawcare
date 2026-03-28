package com.pawcare.modules.appointments.repository;
import com.pawcare.domain.entity.Appointment;
import com.pawcare.domain.enums.AppointmentStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface AppointmentRepository extends JpaRepository<Appointment, UUID> {
    List<Appointment> findByOwnerIdOrderByScheduledAtDesc(UUID ownerId);
    List<Appointment> findByPetIdOrderByScheduledAtDesc(UUID petId);
    Optional<Appointment> findByIdAndOwnerId(UUID id, UUID ownerId);

    @Query("SELECT a FROM Appointment a WHERE a.vet.id = :vetId " +
           "AND a.scheduledAt BETWEEN :from AND :to " +
           "AND a.status NOT IN (com.pawcare.domain.enums.AppointmentStatus.CANCELLED)")
    List<Appointment> findVetAppointmentsInRange(UUID vetId, Instant from, Instant to);

    @Query("SELECT a FROM Appointment a WHERE a.status = :status " +
           "AND a.scheduledAt BETWEEN :from AND :to")
    List<Appointment> findByStatusAndScheduledAtBetween(AppointmentStatus status, Instant from, Instant to);
}
