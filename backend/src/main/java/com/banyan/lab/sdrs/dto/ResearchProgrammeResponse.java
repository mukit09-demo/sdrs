package com.banyan.lab.sdrs.dto;

import com.banyan.lab.sdrs.entity.ResearchStatus;
import com.banyan.lab.sdrs.entity.ResearchTheme;
import com.fasterxml.jackson.annotation.JsonInclude;
import java.util.List;

public record ResearchProgrammeResponse(
        String slug,
        String title,
        ResearchTheme theme,
        ResearchStatus status,
        String summary,
        int startedYear,
        ResearchLeadDto lead,
        List<String> partners,
        List<String> outputs,
        @JsonInclude(JsonInclude.Include.NON_NULL) String imageUrl) {}
