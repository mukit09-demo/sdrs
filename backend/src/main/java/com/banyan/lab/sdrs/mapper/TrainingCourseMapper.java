package com.banyan.lab.sdrs.mapper;

import com.banyan.lab.sdrs.dto.TrainingCourseRequest;
import com.banyan.lab.sdrs.dto.TrainingCourseResponse;
import com.banyan.lab.sdrs.entity.TrainingCourse;
import java.util.List;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

@Mapper(componentModel = "spring", unmappedSourcePolicy = ReportingPolicy.IGNORE)
public interface TrainingCourseMapper {

    TrainingCourseResponse toResponse(TrainingCourse entity);

    List<TrainingCourseResponse> toResponses(List<TrainingCourse> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    TrainingCourse toEntity(TrainingCourseRequest request);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "slug", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void update(TrainingCourseRequest request, @MappingTarget TrainingCourse entity);
}
