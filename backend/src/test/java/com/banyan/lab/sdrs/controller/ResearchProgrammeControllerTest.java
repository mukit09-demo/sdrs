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
import com.banyan.lab.sdrs.dto.ResearchProgrammeResponse;
import com.banyan.lab.sdrs.mapper.ResearchProgrammeMapper;
import com.banyan.lab.sdrs.service.ResearchProgrammeService;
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

@WebMvcTest(ResearchProgrammeController.class)
@Import(SecurityConfig.class)
@TestPropertySource(properties = {
    "sdrs.admin.username=admin",
    "sdrs.admin.password=not-the-real-one"
})
class ResearchProgrammeControllerTest {

    private static final String VALID_BODY = """
            {
              "slug": "low-carbon-concrete-mixes",
              "title": "Low-carbon concrete for structural frames",
              "theme": "Materials",
              "status": "Field trial",
              "summary": "Cement replacement rates above 60 per cent, tested.",
              "startedYear": 2023,
              "lead": { "name": "Dr Farhana Kabir", "role": "Principal Materials Engineer" },
              "partners": ["Imperial College London"],
              "outputs": ["412 cube tests across nine mix designs"]
            }
            """;

    @Autowired
    private MockMvc mvc;

    @MockitoBean
    private ResearchProgrammeService service;

    private static ResearchProgrammeResponse response() {
        return Mappers.getMapper(ResearchProgrammeMapper.class).toResponse(CollectionTestData.programme());
    }

    @Test
    @DisplayName("GET /api/research-programmes serves the ResearchProgramme shape the front end types")
    void testIfListMatchesTheSharedContract() throws Exception {
        when(service.list()).thenReturn(List.of(response()));

        mvc.perform(get("/api/research-programmes"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$", hasSize(1)))
                .andExpect(jsonPath("$[0].slug").value("low-carbon-concrete-mixes"))
                .andExpect(jsonPath("$[0].title").value("Low-carbon concrete for structural frames"))
                .andExpect(jsonPath("$[0].theme").value("Materials"))
                .andExpect(jsonPath("$[0].status").value("Field trial"))
                .andExpect(jsonPath("$[0].summary").exists())
                .andExpect(jsonPath("$[0].startedYear").value(2023))
                .andExpect(jsonPath("$[0].lead.name").value("Dr Farhana Kabir"))
                .andExpect(jsonPath("$[0].lead.role").value("Principal Materials Engineer"))
                .andExpect(jsonPath("$[0].partners[0]").value("Imperial College London"))
                .andExpect(jsonPath("$[0].outputs[0]").value("412 cube tests across nine mix designs"))
                .andExpect(jsonPath("$[0].id").doesNotExist())
                .andExpect(jsonPath("$[0].createdAt").doesNotExist())
                .andExpect(jsonPath("$[0].imageUrl").doesNotExist());
    }

    @Test
    @DisplayName("a missing slug is a 404")
    void testIfMissingSlugIsNotFound() throws Exception {
        when(service.get("nope")).thenThrow(new ResourceNotFoundException("thing", "nope"));

        mvc.perform(get("/api/research-programmes/nope")).andExpect(status().isNotFound());
    }

    @Test
    @DisplayName("writes are rejected without a credential")
    void testIfUnauthenticatedWriteIsRejected() throws Exception {
        mvc.perform(post("/api/research-programmes").contentType(MediaType.APPLICATION_JSON).content(VALID_BODY))
                .andExpect(status().isUnauthorized());
        mvc.perform(delete("/api/research-programmes/low-carbon-concrete-mixes")).andExpect(status().isUnauthorized());

        verify(service, never()).create(any());
        verify(service, never()).delete(any());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    @DisplayName("an admin can create, update and delete")
    void testIfAdminCanWrite() throws Exception {
        when(service.create(any())).thenReturn(response());

        mvc.perform(post("/api/research-programmes").contentType(MediaType.APPLICATION_JSON).content(VALID_BODY))
                .andExpect(status().isCreated())
                .andExpect(header().string("Location", "/api/research-programmes/low-carbon-concrete-mixes"));

        mvc.perform(put("/api/research-programmes/low-carbon-concrete-mixes")
                        .contentType(MediaType.APPLICATION_JSON).content(VALID_BODY))
                .andExpect(status().isNoContent());

        mvc.perform(delete("/api/research-programmes/low-carbon-concrete-mixes")).andExpect(status().isNoContent());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    @DisplayName("an unknown enum label is a 400 that names the valid ones")
    void testIfUnknownLabelIsBadRequest() throws Exception {
        mvc.perform(post("/api/research-programmes")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(VALID_BODY.replace("\"Field trial\"", "\"Abandoned\"")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value(containsString("Field trial")));

        verify(service, never()).create(any());
    }
}
