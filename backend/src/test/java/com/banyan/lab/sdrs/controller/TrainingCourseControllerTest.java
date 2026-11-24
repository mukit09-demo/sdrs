package com.banyan.lab.sdrs.controller;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.hasSize;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.banyan.lab.sdrs.config.SecurityConfig;
import com.banyan.lab.sdrs.dto.TrainingCourseResponse;
import com.banyan.lab.sdrs.mapper.TrainingCourseMapper;
import com.banyan.lab.sdrs.service.TrainingCourseService;
import com.banyan.lab.sdrs.exception.ResourceNotFoundException;
import com.banyan.lab.sdrs.support.CollectionTestData;
import java.util.List;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.mapstruct.factory.Mappers;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(TrainingCourseController.class)
@Import(SecurityConfig.class)
@TestPropertySource(properties = {
    "sdrs.admin.username=admin",
    "sdrs.admin.password=not-the-real-one"
})
class TrainingCourseControllerTest {

    private static final String VALID_BODY = """
            {
              "slug": "whole-life-carbon-assessment",
              "title": "Whole life carbon assessment",
              "discipline": "Sustainability",
              "format": "Hybrid",
              "level": "Intermediate",
              "duration": "3 days",
              "summary": "Build a whole life carbon assessment from a real project.",
              "outcomes": ["Set a study boundary you can justify"],
              "nextStartsAt": "2026-10-19"
            }
            """;

    @Autowired
    private MockMvc mvc;

    @MockitoBean
    private TrainingCourseService service;

    private static TrainingCourseResponse response() {
        return Mappers.getMapper(TrainingCourseMapper.class).toResponse(CollectionTestData.course());
    }

    @Test
    @DisplayName("GET /api/training-courses serves the TrainingCourse shape the front end types")
    void testIfListMatchesTheSharedContract() throws Exception {
        when(service.list()).thenReturn(List.of(response()));

        mvc.perform(get("/api/training-courses"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].slug").value("whole-life-carbon-assessment"))
                .andExpect(jsonPath("$[0].title").value("Whole life carbon assessment"))
                .andExpect(jsonPath("$[0].discipline").value("Sustainability"))
                .andExpect(jsonPath("$[0].format").value("Hybrid"))
                .andExpect(jsonPath("$[0].level").value("Intermediate"))
                .andExpect(jsonPath("$[0].duration").value("3 days"))
                .andExpect(jsonPath("$[0].summary").exists())
                .andExpect(jsonPath("$[0].outcomes[0]").value("Set a study boundary you can justify"))
                .andExpect(jsonPath("$[0].nextStartsAt").value("2026-10-19"))
                .andExpect(jsonPath("$[0].id").doesNotExist())
                .andExpect(jsonPath("$[0].createdAt").doesNotExist())
                .andExpect(jsonPath("$[0].imageUrl").doesNotExist());
    }

    @Test
    @DisplayName("a missing slug is a 404")
    void testIfMissingSlugIsNotFound() throws Exception {
        when(service.get("nope")).thenThrow(new ResourceNotFoundException("thing", "nope"));

        mvc.perform(get("/api/training-courses/nope")).andExpect(status().isNotFound());
    }

    @Test
    @DisplayName("writes are rejected without a credential")
    void testIfUnauthenticatedWriteIsRejected() throws Exception {
        mvc.perform(post("/api/training-courses").contentType(MediaType.APPLICATION_JSON).content(VALID_BODY))
                .andExpect(status().isUnauthorized());
        mvc.perform(delete("/api/training-courses/whole-life-carbon-assessment")).andExpect(status().isUnauthorized());

        verify(service, never()).create(any());
        verify(service, never()).delete(any());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    @DisplayName("an admin can create, update and delete")
    void testIfAdminCanWrite() throws Exception {
        when(service.create(any())).thenReturn(response());

        mvc.perform(post("/api/training-courses").contentType(MediaType.APPLICATION_JSON).content(VALID_BODY))
                .andExpect(status().isCreated())
                .andExpect(header().string("Location", "/api/training-courses/whole-life-carbon-assessment"));

        mvc.perform(put("/api/training-courses/whole-life-carbon-assessment")
                        .contentType(MediaType.APPLICATION_JSON).content(VALID_BODY))
                .andExpect(status().isNoContent());

        mvc.perform(delete("/api/training-courses/whole-life-carbon-assessment")).andExpect(status().isNoContent());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    @DisplayName("an unknown enum label is a 400 that names the valid ones")
    void testIfUnknownLabelIsBadRequest() throws Exception {
        mvc.perform(post("/api/training-courses")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(VALID_BODY.replace("\"Hybrid\"", "\"Correspondence\"")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(containsString("In person")));

        verify(service, never()).create(any());
    }
}
