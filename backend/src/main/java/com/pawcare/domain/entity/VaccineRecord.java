package com.pawcare.domain.entity;

import com.pawcare.domain.enums.VaccineStatus;
import jakarta.persistence.*;
import lombok.*;
import org.hibernate.annotations.SQLDelete;
import org.hibernate.envers.Audited;
import java.time.LocalDate;

@Entity @Table(name = "vaccine_records")
@Audited
@SQLDelete(sql = "UPDATE vaccine_records SET deleted_at = now() WHERE id = ?")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class VaccineRecord extends BaseEntity {
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "pet_id", nullable = false)
    private Pet pet;

    @Column(nullable = false)
    private String vaccineName;

    @Column
    private LocalDate givenDate;

    @Column
    private LocalDate dueDate;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    @Builder.Default
    private VaccineStatus status = VaccineStatus.UPCOMING;
}
