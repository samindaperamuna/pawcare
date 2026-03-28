package com.pawcare.modules.vaccines.controller;

import com.pawcare.infrastructure.response.ApiResponse;
import com.pawcare.modules.vaccines.dto.*;
import com.pawcare.modules.vaccines.service.VaccineService;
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
@RequestMapping("/api/v1/pets/{petId}/vaccines")
@Tag(name = "Vaccines")
@RequiredArgsConstructor
public class VaccineController {
    private final VaccineService vaccineService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<VaccineDto>>> getAll(@PathVariable UUID petId) {
        return ResponseEntity.ok(ApiResponse.ok(vaccineService.getForPet(petId)));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<VaccineDto>> create(@PathVariable UUID petId,
            @Valid @RequestBody CreateVaccineRequest req, @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(vaccineService.create(petId, req, uid)));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<VaccineDto>> update(@PathVariable UUID petId,
            @PathVariable UUID id, @RequestBody CreateVaccineRequest req) {
        return ResponseEntity.ok(ApiResponse.ok(vaccineService.update(id, req)));
    }
}
