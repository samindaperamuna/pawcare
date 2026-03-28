package com.pawcare.modules.appointments.controller;

import com.pawcare.infrastructure.response.ApiResponse;
import com.pawcare.modules.appointments.dto.*;
import com.pawcare.modules.appointments.service.AppointmentService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/appointments")
@Tag(name = "Appointments")
@RequiredArgsConstructor
public class AppointmentController {
    private final AppointmentService appointmentService;

    @GetMapping
    @Operation(summary = "Get all my appointments")
    public ResponseEntity<ApiResponse<List<AppointmentDto>>> getAll(@AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok(appointmentService.getMyAppointments(uid)));
    }

    @GetMapping("/{id}")
    @Operation(summary = "Get a single appointment")
    public ResponseEntity<ApiResponse<AppointmentDto>> getOne(@PathVariable UUID id, @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok(appointmentService.getAppointment(id, uid)));
    }

    @PostMapping
    @Operation(summary = "Book an appointment")
    public ResponseEntity<ApiResponse<AppointmentDto>> book(@Valid @RequestBody BookAppointmentRequest req, @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok("Appointment booked", appointmentService.book(req, uid)));
    }

    @PatchMapping("/{id}/cancel")
    @Operation(summary = "Cancel an appointment")
    public ResponseEntity<ApiResponse<AppointmentDto>> cancel(@PathVariable UUID id, @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok("Appointment cancelled", appointmentService.cancel(id, uid)));
    }

    @PatchMapping("/{id}/complete")
    @Operation(summary = "Mark appointment as completed (vet use)")
    public ResponseEntity<ApiResponse<AppointmentDto>> complete(@PathVariable UUID id, @RequestBody CompleteAppointmentRequest req) {
        return ResponseEntity.ok(ApiResponse.ok(appointmentService.complete(id, req.notes())));
    }
}
