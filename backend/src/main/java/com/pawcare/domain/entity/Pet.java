package com.pawcare.domain.entity;

import com.pawcare.domain.enums.Species;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLDelete;
import org.hibernate.envers.Audited;
import org.hibernate.envers.NotAudited;
import org.hibernate.envers.RelationTargetAuditMode;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "pets")
@Audited
@SQLDelete(sql = """
    UPDATE pets
    SET deleted_at = now(), deleted_by = current_setting('app.current_user_id', true)::uuid
    WHERE id = ?
    """)
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class Pet extends BaseEntity {

    @Audited(targetAuditMode = RelationTargetAuditMode.NOT_AUDITED)
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "owner_id", nullable = false)
    private User owner;

    @Column(nullable = false)
    private String name;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private Species species;

    @Column
    private String breed;

    @Column(length = 10)
    private String gender;

    @Column
    private LocalDate dob;

    @Column(precision = 5, scale = 2)
    private BigDecimal weightKg;

    @Column(nullable = false)
    @Builder.Default
    private boolean neutered = false;

    @Column(unique = true)
    private String microchip;

    @Column
    private String insurance;

    @Column
    private String bloodType;

    @Column
    private String emoji;

    // ── Relationships ─────────────────────────────────────
    @OneToMany(mappedBy = "pet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Appointment> appointments = new ArrayList<>();

    @OneToMany(mappedBy = "pet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<VaccineRecord> vaccineRecords = new ArrayList<>();

    @OneToMany(mappedBy = "pet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<MedicalRecord> medicalRecords = new ArrayList<>();

    @NotAudited
    @OneToMany(mappedBy = "pet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<WeightEntry> weightHistory = new ArrayList<>();
}
