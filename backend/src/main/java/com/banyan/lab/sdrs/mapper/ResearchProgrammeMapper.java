package com.banyan.lab.sdrs.mapper;

import com.banyan.lab.sdrs.dto.ResearchProgrammeRequest;
import com.banyan.lab.sdrs.dto.ResearchProgrammeResponse;
import com.banyan.lab.sdrs.entity.ResearchProgramme;
import java.util.List;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.MappingTarget;
import org.mapstruct.ReportingPolicy;

@Mapper(componentModel = "spring", unmappedSourcePolicy = ReportingPolicy.IGNORE)
public interface ResearchProgrammeMapper {

    ResearchProgrammeResponse toResponse(ResearchProgramme entity);

    List<ResearchProgrammeResponse> toResponses(List<ResearchProgramme> entities);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    ResearchProgramme toEntity(ResearchProgrammeRequest request);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "slug", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "updatedAt", ignore = true)
    void update(ResearchProgrammeRequest request, @MappingTarget ResearchProgramme entity);
}
