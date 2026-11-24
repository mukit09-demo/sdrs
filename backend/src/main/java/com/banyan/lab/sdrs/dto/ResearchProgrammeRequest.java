package com.banyan.lab.sdrs.dto;

import com.banyan.lab.sdrs.entity.ResearchStatus;
import com.banyan.lab.sdrs.entity.ResearchTheme;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.util.List;

public record ResearchProgrammeRequest(
        @NotBlank
        @Size(max = 160)
        @Pattern(
                regexp = "[a-z0-9]+(?:-[a-z0-9]+)*",
                message = "must be lower-case words separated by single hyphens")
        String slug,

        @NotBlank @Size(max = 200) String title,

        @NotNull ResearchTheme theme,

        @NotNull ResearchStatus status,

        @NotBlank @Size(max = 2000) String summary,

        @Min(1900) @Max(2100) int startedYear,

        @Valid @NotNull ResearchLeadDto lead,

        @NotNull List<@NotBlank @Size(max = 300) String> partners,

        @NotNull List<@NotBlank @Size(max = 400) String> outputs,

        @Size(max = 600) String imageUrl) {}
