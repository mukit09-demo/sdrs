package com.banyan.lab.sdrs.dto;

import com.banyan.lab.sdrs.entity.TrainingFormat;
import com.banyan.lab.sdrs.entity.TrainingLevel;
import com.fasterxml.jackson.annotation.JsonFormat;
import com.fasterxml.jackson.annotation.JsonInclude;
import java.time.LocalDate;
import java.util.List;

public record TrainingCourseResponse(
        String slug,
        String title,
        String discipline,
        TrainingFormat format,
        TrainingLevel level,
        String duration,
        String summary,
        List<String> outcomes,
        @JsonFormat(shape = JsonFormat.Shape.STRING, pattern = "yyyy-MM-dd") LocalDate nextStartsAt,
        @JsonInclude(JsonInclude.Include.NON_NULL) String imageUrl) {}
