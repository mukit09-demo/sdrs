package com.banyan.lab.sdrs.mapper;

import static org.assertj.core.api.Assertions.assertThat;

import com.banyan.lab.sdrs.dto.ResearchLeadDto;
import com.banyan.lab.sdrs.dto.ResearchProgrammeRequest;
import com.banyan.lab.sdrs.dto.ResearchProgrammeResponse;
import com.banyan.lab.sdrs.entity.ResearchProgramme;
import com.banyan.lab.sdrs.entity.ResearchStatus;
import com.banyan.lab.sdrs.entity.ResearchTheme;
import com.banyan.lab.sdrs.support.CollectionTestData;
import java.util.List;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mapstruct.factory.Mappers;

class ResearchProgrammeMapperTest {

    private final ResearchProgrammeMapper mapper = Mappers.getMapper(ResearchProgrammeMapper.class);

    private static ResearchProgrammeRequest request(String slug) {
        return new ResearchProgrammeRequest(
                slug, "Bamboo as a structural material", ResearchTheme.MATERIALS,
                ResearchStatus.ACTIVE, "Characteristic values for bamboo.", 2025,
                new ResearchLeadDto("Rezwana Alam", "Senior Structural Engineer"),
                List.of("INBAR"), List.of("180 specimens tested"), "https://example.com/image.jpg");
    }

    @Test
    @DisplayName("maps every field onto the wire shape")
    void testIfToResponseMapsEveryField() {
        ResearchProgrammeResponse response = mapper.toResponse(CollectionTestData.programme());

        assertThat(response.slug()).isEqualTo(CollectionTestData.PROGRAMME_SLUG);
        assertThat(response.theme().getLabel()).isEqualTo("Materials");
        assertThat(response.status().getLabel()).isEqualTo("Field trial");
        assertThat(response.startedYear()).isEqualTo(2023);
        assertThat(response.lead()).isEqualTo(
                new ResearchLeadDto("Dr Farhana Kabir", "Principal Materials Engineer"));
        assertThat(response.partners()).containsExactly("Imperial College London");
        assertThat(response.outputs()).containsExactly("412 cube tests across nine mix designs");
        assertThat(response.imageUrl()).isNull();
    }

    @Test
    @DisplayName("toEntity ignores the server-owned fields")
    void testIfToEntityIgnoresServerFields() {
        ResearchProgramme entity = mapper.toEntity(request("new-slug"));

        assertThat(entity.getId()).isNull();
        assertThat(entity.getCreatedAt()).isNull();
        assertThat(entity.getSlug()).isEqualTo("new-slug");
        assertThat(entity.getImageUrl()).isEqualTo("https://example.com/image.jpg");
    }

    @Test
    @DisplayName("update keeps the id and slug and replaces the rest in place")
    void testIfUpdateKeepsIdAndSlug() {
        ResearchProgramme existing = CollectionTestData.programme();
        existing.setId(3L);
        String slug = existing.getSlug();

        mapper.update(request("a-different-slug"), existing);

        assertThat(existing.getId()).isEqualTo(3L);
        assertThat(existing.getSlug()).isEqualTo(slug);
        assertThat(existing.getStatus()).isEqualTo(ResearchStatus.ACTIVE);
        assertThat(existing.getLead().getName()).isEqualTo("Rezwana Alam");
        assertThat(existing.getPartners()).containsExactly("INBAR");
        assertThat(existing.getOutputs()).containsExactly("180 specimens tested");
    }

    @Test
    @DisplayName("null maps to null")
    void testIfNullMapsToNull() {
        assertThat(mapper.toResponse(null)).isNull();
        assertThat(mapper.toEntity(null)).isNull();
        assertThat(mapper.toResponses(List.of())).isEmpty();
    }
}
