package com.banyan.lab.sdrs.dto;

import com.banyan.lab.sdrs.entity.TrainingFormat;
import com.banyan.lab.sdrs.entity.TrainingLevel;
import com.fasterxml.jackson.annotation.JsonFormat;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;
import java.util.List;

public record TrainingCourseRequest(
        @NotBlank
        @Size(max = 160)
        @Pattern(
                regexp = "[a-z0-9]+(?:-[a-z0-9]+)*",
                message = "must be lower-case words separated by single hyphens")
        String slug,

        @NotBlank @Size(max = 200) String title,

        @NotBlank @Size(max = 160) String discipline,

        @NotNull TrainingFormat format,

        @NotNull TrainingLevel level,

        @NotBlank @Size(max = 80) String duration,

        @NotBlank @Size(max = 2000) String summary,

        @NotNull List<@NotBlank @Size(max = 300) String> outcomes,

        @NotNull
        @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd")
        LocalDate nextStartsAt,

        @Size(max = 600) String imageUrl) {}
