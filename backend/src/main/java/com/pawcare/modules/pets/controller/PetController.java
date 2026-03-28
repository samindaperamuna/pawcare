package com.pawcare.modules.pets.controller;

import com.pawcare.infrastructure.response.ApiResponse;
import com.pawcare.modules.pets.dto.*;
import com.pawcare.modules.pets.service.PetService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.security.SecurityScheme;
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
@RequestMapping("/api/v1/pets")
@Tag(name = "Pets")
@RequiredArgsConstructor
public class PetController {
    private final PetService petService;

    @Operation(summary = "List all my pets")
    @GetMapping
    public ResponseEntity<ApiResponse<List<PetSummaryDto>>> getMyPets(@AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok(petService.getMyPets(uid)));
    }

    @Operation(summary = "Get pet details")
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<PetDetailDto>> getPet(@PathVariable UUID id, @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok(petService.getPet(id, uid)));
    }

    @Operation(summary = "Add a new pet")
    @PostMapping
    public ResponseEntity<ApiResponse<PetDetailDto>> createPet(@Valid @RequestBody CreatePetRequest req,
            @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(petService.createPet(req, uid)));
    }

    @Operation(summary = "Update pet details")
    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<PetDetailDto>> updatePet(@PathVariable UUID id, @RequestBody UpdatePetRequest req,
            @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok(petService.updatePet(id, req, uid)));
    }

    @Operation(summary = "Delete a pet (soft delete)")
    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deletePet(@PathVariable UUID id, @AuthenticationPrincipal UUID uid) {
        petService.deletePet(id, uid);
        return ResponseEntity.ok(ApiResponse.ok("Pet deleted", null));
    }

    @Operation(summary = "Get weight history")
    @GetMapping("/{id}/weight-history")
    public ResponseEntity<ApiResponse<List<WeightEntryDto>>> getWeightHistory(@PathVariable UUID id,
            @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.ok(ApiResponse.ok(petService.getWeightHistory(id, uid)));
    }

    @Operation(summary = "Log a weight entry")
    @PostMapping("/{id}/weight")
    public ResponseEntity<ApiResponse<WeightEntryDto>> addWeight(@PathVariable UUID id,
            @Valid @RequestBody AddWeightRequest req, @AuthenticationPrincipal UUID uid) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok(petService.addWeight(id, req, uid)));
    }
}
