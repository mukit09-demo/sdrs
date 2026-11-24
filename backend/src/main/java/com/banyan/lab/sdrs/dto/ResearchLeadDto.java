package com.banyan.lab.sdrs.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ResearchLeadDto(
        @NotBlank @Size(max = 160) String name,
        @NotBlank @Size(max = 160) String role) {}
