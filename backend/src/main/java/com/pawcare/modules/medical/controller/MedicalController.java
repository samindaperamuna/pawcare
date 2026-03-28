package com.pawcare.modules.medical.controller;

import com.pawcare.infrastructure.response.ApiResponse;
import com.pawcare.modules.medical.dto.*;
import com.pawcare.modules.medical.service.MedicalService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/pets/{petId}/records")
@Tag(name = "Medical Records")
@RequiredArgsConstructor
public class MedicalController {
    private final MedicalService medicalService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<MedicalRecordDto>>> getAll(@PathVariable UUID petId) {
        return ResponseEntity.ok(ApiResponse.ok(medicalService.getForPet(petId)));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<MedicalRecordDto>> getOne(@PathVariable UUID petId, @PathVariable UUID id) {
        return ResponseEntity.ok(ApiResponse.ok(medicalService.getOne(petId, id)));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<MedicalRecordDto>> create(@PathVariable UUID petId,
            @Valid @RequestBody CreateMedicalRecordRequest req) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(medicalService.create(petId, req)));
    }
}
