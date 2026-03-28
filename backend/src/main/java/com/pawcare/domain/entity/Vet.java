package com.pawcare.domain.entity;

import com.pawcare.domain.enums.AvailabilityStatus;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLDelete;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "vets")
@SQLDelete(sql = "UPDATE vets SET deleted_at = now() WHERE id = ?")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Vet extends BaseEntity {

    @Column(nullable = false)
    private String fullName;

    @Column
    private String specialty;

    @Column
    private int experienceYears;

    @Column(precision = 3, scale = 1)
    private java.math.BigDecimal rating;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private AvailabilityStatus availability = AvailabilityStatus.AVAILABLE;

    @Column
    private String photoEmoji;

    @Column
    private String bio;

    @OneToMany(mappedBy = "vet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<VetSchedule> schedules = new ArrayList<>();

    @OneToMany(mappedBy = "vet")
    @Builder.Default
    private List<Appointment> appointments = new ArrayList<>();
}
