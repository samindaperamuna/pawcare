package com.pawcare.modules.vets.controller;

import com.pawcare.infrastructure.response.ApiResponse;
import com.pawcare.modules.appointments.dto.AvailableSlotDto;
import com.pawcare.modules.vets.dto.VetDto;
import com.pawcare.modules.vets.service.VetService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vets")
@Tag(name = "Vets")
@RequiredArgsConstructor
public class VetController {
    private final VetService vetService;

    @Operation(summary = "List all vets, optionally filter by specialty")
    @GetMapping
    public ResponseEntity<ApiResponse<List<VetDto>>> getAll(@RequestParam(required = false) String specialty) {
        return ResponseEntity.ok(ApiResponse.ok(vetService.getAllVets(specialty)));
    }

    @Operation(summary = "Get vet details")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<VetDto>> getOne(@PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.ok(vetService.getVet(id)));
    }

    @Operation(summary = "Get available booking slots for a vet on a date")
    @GetMapping("/{id}/available-slots")
    public ResponseEntity<ApiResponse<List<AvailableSlotDto>>> getSlots(
            @PathVariable UUID id, @RequestParam LocalDate date) {
        return ResponseEntity.ok(ApiResponse.ok(vetService.getAvailableSlots(id, date)));
    }
}
