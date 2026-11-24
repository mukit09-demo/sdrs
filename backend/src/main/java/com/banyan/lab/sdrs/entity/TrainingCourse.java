package com.banyan.lab.sdrs.entity;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OrderColumn;
import jakarta.persistence.SequenceGenerator;
import jakarta.persistence.Table;
import jakarta.persistence.UniqueConstraint;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

@Entity
@Table(
        name = "training_course",
        uniqueConstraints = @UniqueConstraint(
                name = "uk_training_course_slug", columnNames = "slug"))
@Getter
@Setter
public class TrainingCourse {

    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "training_course_id_generator")
    @SequenceGenerator(
            name = "training_course_id_generator",
            sequenceName = "training_course_id_seq",
            allocationSize = 1)
    @Column(name = "id", nullable = false, updatable = false)
    private Long id;

    @NotBlank
    @Size(max = 160)
    @Column(name = "slug", length = 160, nullable = false)
    private String slug;

    @NotBlank
    @Size(max = 200)
    @Column(name = "title", length = 200, nullable = false)
    private String title;

    @NotBlank
    @Size(max = 160)
    @Column(name = "discipline", length = 160, nullable = false)
    private String discipline;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "format", length = 40, nullable = false)
    private TrainingFormat format;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "level", length = 40, nullable = false)
    private TrainingLevel level;

    @NotBlank
    @Size(max = 80)
    @Column(name = "duration", length = 80, nullable = false)
    private String duration;

    @NotBlank
    @Size(max = 2000)
    @Column(name = "summary", length = 2000, nullable = false)
    private String summary;

    @NotNull
    @Column(name = "next_starts_at", nullable = false)
    private LocalDate nextStartsAt;

    @Size(max = 600)
    @Column(name = "image_url", length = 600)
    private String imageUrl;

    @BatchSize(size = 50)
    @ElementCollection(fetch = FetchType.LAZY)
    @CollectionTable(name = "training_course_outcome",
            joinColumns = @JoinColumn(name = "course_id", nullable = false))
    @OrderColumn(name = "position", nullable = false)
    @Column(name = "outcome", length = 300, nullable = false)
    private List<String> outcomes = new ArrayList<>();

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;
}
