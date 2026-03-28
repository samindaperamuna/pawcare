package com.pawcare.modules.appointments.dto;
import com.pawcare.domain.entity.Appointment;
public class AppointmentMapper {
    public static AppointmentDto toDto(Appointment a) {
        return new AppointmentDto(a.getId(),
            a.getPet().getId(), a.getPet().getName(), a.getPet().getEmoji(),
            a.getVet().getId(), a.getVet().getFullName(),
            a.getScheduledAt(), a.getReason(), a.getStatus(), a.getNotes());
    }
}
