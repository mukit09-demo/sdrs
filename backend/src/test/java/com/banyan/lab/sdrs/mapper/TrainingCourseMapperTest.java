package com.banyan.lab.sdrs.mapper;

import static org.assertj.core.api.Assertions.assertThat;

import com.banyan.lab.sdrs.dto.TrainingCourseRequest;
import com.banyan.lab.sdrs.dto.TrainingCourseResponse;
import com.banyan.lab.sdrs.entity.TrainingCourse;
import com.banyan.lab.sdrs.entity.TrainingFormat;
import com.banyan.lab.sdrs.entity.TrainingLevel;
import com.banyan.lab.sdrs.support.CollectionTestData;
import java.time.LocalDate;
import java.util.List;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mapstruct.factory.Mappers;

class TrainingCourseMapperTest {

    private final TrainingCourseMapper mapper = Mappers.getMapper(TrainingCourseMapper.class);

    private static TrainingCourseRequest request(String slug) {
        return new TrainingCourseRequest(
                slug, "Flood risk fundamentals", "Water and resilience", TrainingFormat.ONLINE,
                TrainingLevel.INTRODUCTORY, "6 weeks, part time", "How flood risk is assessed.",
                List.of("Read a flood map"), LocalDate.of(2026, 10, 5), "https://example.com/image.jpg");
    }

    @Test
    @DisplayName("maps every field onto the wire shape")
    void testIfToResponseMapsEveryField() {
        TrainingCourseResponse response = mapper.toResponse(CollectionTestData.course());

        assertThat(response.slug()).isEqualTo(CollectionTestData.COURSE_SLUG);
        assertThat(response.format().getLabel()).isEqualTo("Hybrid");
        assertThat(response.level().getLabel()).isEqualTo("Intermediate");
        assertThat(response.duration()).isEqualTo("3 days");
        assertThat(response.outcomes()).containsExactly("Set a study boundary you can justify");
        assertThat(response.nextStartsAt()).isEqualTo(LocalDate.of(2026, 10, 19));
        assertThat(response.imageUrl()).isNull();
    }

    @Test
    @DisplayName("toEntity ignores the server-owned fields")
    void testIfToEntityIgnoresServerFields() {
        TrainingCourse entity = mapper.toEntity(request("new-slug"));

        assertThat(entity.getId()).isNull();
        assertThat(entity.getCreatedAt()).isNull();
        assertThat(entity.getSlug()).isEqualTo("new-slug");
        assertThat(entity.getImageUrl()).isEqualTo("https://example.com/image.jpg");
    }

    @Test
    @DisplayName("update keeps the id and slug and replaces the rest in place")
    void testIfUpdateKeepsIdAndSlug() {
        TrainingCourse existing = CollectionTestData.course();
        existing.setId(3L);
        String slug = existing.getSlug();

        mapper.update(request("a-different-slug"), existing);

        assertThat(existing.getId()).isEqualTo(3L);
        assertThat(existing.getSlug()).isEqualTo(slug);
        assertThat(existing.getFormat()).isEqualTo(TrainingFormat.ONLINE);
        assertThat(existing.getOutcomes()).containsExactly("Read a flood map");
        assertThat(existing.getNextStartsAt()).isEqualTo(LocalDate.of(2026, 10, 5));
    }

    @Test
    @DisplayName("null maps to null")
    void testIfNullMapsToNull() {
        assertThat(mapper.toResponse(null)).isNull();
        assertThat(mapper.toEntity(null)).isNull();
        assertThat(mapper.toResponses(List.of())).isEmpty();
    }
}
