package com.banyan.lab.sdrs.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

import com.banyan.lab.sdrs.dto.ResearchLeadDto;
import com.banyan.lab.sdrs.dto.ResearchProgrammeRequest;
import com.banyan.lab.sdrs.dto.ResearchProgrammeResponse;
import com.banyan.lab.sdrs.entity.ResearchProgramme;
import com.banyan.lab.sdrs.entity.ResearchStatus;
import com.banyan.lab.sdrs.entity.ResearchTheme;
import com.banyan.lab.sdrs.exception.DuplicateResourceException;
import com.banyan.lab.sdrs.exception.ResourceNotFoundException;
import com.banyan.lab.sdrs.mapper.ResearchProgrammeMapper;
import com.banyan.lab.sdrs.repository.ResearchProgrammeRepository;
import com.banyan.lab.sdrs.support.CollectionTestData;
import java.util.List;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mapstruct.factory.Mappers;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.Sort;

@ExtendWith(MockitoExtension.class)
class ResearchProgrammeServiceTest {

    private static final String SLUG = CollectionTestData.PROGRAMME_SLUG;

    @Mock
    private ResearchProgrammeRepository repository;

    private ResearchProgrammeService service;

    @BeforeEach
    void setUp() {
        service = new ResearchProgrammeService(repository, Mappers.getMapper(ResearchProgrammeMapper.class));
    }

    private static ResearchProgrammeRequest request(String slug) {
        return new ResearchProgrammeRequest(
                slug, "A new title", ResearchTheme.RESILIENCE, ResearchStatus.PUBLISHED,
                "A new summary", 2024, new ResearchLeadDto("Tanvir Hossain", "Resilience Lead"),
                List.of(), List.of(), null);
    }

    @Test
    @DisplayName("list keeps insertion order")
    void testIfListSortsById() {
        when(repository.findAll(any(Sort.class))).thenReturn(List.of(CollectionTestData.programme()));

        assertThat(service.list()).extracting(ResearchProgrammeResponse::slug).containsExactly(SLUG);

        ArgumentCaptor<Sort> sort = ArgumentCaptor.forClass(Sort.class);
        verify(repository).findAll(sort.capture());
        assertThat(sort.getValue()).isEqualTo(Sort.by("id"));
    }

    @Test
    @DisplayName("a slug that does not exist is not found")
    void testIfGetThrowsNotFoundForUnknownSlug() {
        when(repository.findBySlug("nope")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.get("nope"))
                .isInstanceOf(ResourceNotFoundException.class)
                .hasMessageContaining("nope");
    }

    @Test
    @DisplayName("create saves a new entity and returns its wire shape")
    void testIfCreateSaves() {
        when(repository.existsBySlug("fresh")).thenReturn(false);
        when(repository.save(any())).thenAnswer(invocation -> invocation.getArgument(0));

        assertThat(service.create(request("fresh")).slug()).isEqualTo("fresh");
    }

    @Test
    @DisplayName("creating over an existing slug conflicts instead of replacing")
    void testIfCreateThrowsConflictForExistingSlug() {
        when(repository.existsBySlug(SLUG)).thenReturn(true);

        assertThatThrownBy(() -> service.create(request(SLUG)))
                .isInstanceOf(DuplicateResourceException.class);
        verify(repository, never()).save(any());
    }

    @Test
    @DisplayName("update replaces the managed entity's fields in place")
    void testIfUpdateReplacesInPlace() {
        ResearchProgramme existing = CollectionTestData.programme();
        when(repository.findBySlug(SLUG)).thenReturn(Optional.of(existing));

        ResearchProgrammeResponse updated = service.update(SLUG, request(SLUG));

        assertThat(existing.getTitle()).isEqualTo("A new title");
        assertThat(updated.title()).isEqualTo("A new title");
        verify(repository, never()).save(any());
    }

    @Test
    @DisplayName("a body slug that disagrees with the path is refused before any lookup")
    void testIfUpdateRefusesSlugMismatch() {
        assertThatThrownBy(() -> service.update(SLUG, request("other")))
                .isInstanceOf(IllegalArgumentException.class)
                .hasMessageContaining("other");
        verifyNoInteractions(repository);
    }

    @Test
    @DisplayName("delete removes the entity found at the slug")
    void testIfDeleteRemoves() {
        ResearchProgramme existing = CollectionTestData.programme();
        when(repository.findBySlug(SLUG)).thenReturn(Optional.of(existing));

        service.delete(SLUG);

        verify(repository).delete(existing);
    }

    @Test
    @DisplayName("deleting something absent is a 404, not a silent success")
    void testIfDeleteThrowsNotFoundForUnknownSlug() {
        when(repository.findBySlug("nope")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.delete("nope")).isInstanceOf(ResourceNotFoundException.class);
        verify(repository, never()).delete(any(ResearchProgramme.class));
    }
}
