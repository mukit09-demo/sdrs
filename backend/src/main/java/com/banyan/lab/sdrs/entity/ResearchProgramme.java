package com.banyan.lab.sdrs.entity;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Embedded;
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
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import lombok.Getter;
import lombok.Setter;
import org.hibernate.annotations.BatchSize;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

@Entity
@Table(
        name = "research_programme",
        uniqueConstraints = @UniqueConstraint(
                name = "uk_research_programme_slug", columnNames = "slug"))
@Getter
@Setter
public class ResearchProgramme {

    @Id
    @GeneratedValue(strategy = GenerationType.SEQUENCE, generator = "research_programme_id_generator")
    @SequenceGenerator(
            name = "research_programme_id_generator",
            sequenceName = "research_programme_id_seq",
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

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "theme", length = 40, nullable = false)
    private ResearchTheme theme;

    @NotNull
    @Enumerated(EnumType.STRING)
    @Column(name = "status", length = 40, nullable = false)
    private ResearchStatus status;

    @NotBlank
    @Size(max = 2000)
    @Column(name = "summary", length = 2000, nullable = false)
    private String summary;

    @Column(name = "started_year", nullable = false)
    private int startedYear;

    @Valid
    @NotNull
    @Embedded
    private ResearchLead lead;

    @Size(max = 600)
    @Column(name = "image_url", length = 600)
    private String imageUrl;

    @BatchSize(size = 50)
    @ElementCollection(fetch = FetchType.LAZY)
    @CollectionTable(name = "research_programme_partner",
            joinColumns = @JoinColumn(name = "programme_id", nullable = false))
    @OrderColumn(name = "position", nullable = false)
    @Column(name = "partner", length = 300, nullable = false)
    private List<String> partners = new ArrayList<>();

    @BatchSize(size = 50)
    @ElementCollection(fetch = FetchType.LAZY)
    @CollectionTable(name = "research_programme_output",
            joinColumns = @JoinColumn(name = "programme_id", nullable = false))
    @OrderColumn(name = "position", nullable = false)
    @Column(name = "output", length = 400, nullable = false)
    private List<String> outputs = new ArrayList<>();

    @CreationTimestamp
    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt;

    @UpdateTimestamp
    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt;
}
