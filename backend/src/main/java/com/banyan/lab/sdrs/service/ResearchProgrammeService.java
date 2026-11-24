package com.banyan.lab.sdrs.service;

import com.banyan.lab.sdrs.config.CacheNames;
import com.banyan.lab.sdrs.dto.ResearchProgrammeRequest;
import com.banyan.lab.sdrs.dto.ResearchProgrammeResponse;
import com.banyan.lab.sdrs.entity.ResearchProgramme;
import com.banyan.lab.sdrs.exception.DuplicateResourceException;
import com.banyan.lab.sdrs.exception.ResourceNotFoundException;
import com.banyan.lab.sdrs.mapper.ResearchProgrammeMapper;
import com.banyan.lab.sdrs.repository.ResearchProgrammeRepository;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.cache.annotation.CacheEvict;
import org.springframework.cache.annotation.Cacheable;
import org.springframework.cache.annotation.Caching;
import org.springframework.data.domain.Sort;
import org.springframework.transaction.annotation.Transactional;

@org.springframework.stereotype.Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class ResearchProgrammeService {

    private static final String RESOURCE = "research programme";

    private static final Sort ORDER = Sort.by("id");

    private final ResearchProgrammeRepository repository;
    private final ResearchProgrammeMapper mapper;

    @Cacheable(cacheNames = CacheNames.RESEARCH_PROGRAMMES, key = "'all'")
    public List<ResearchProgrammeResponse> list() {
        return mapper.toResponses(repository.findAll(ORDER));
    }

    @Cacheable(cacheNames = CacheNames.RESEARCH_PROGRAMME, key = "#slug")
    public ResearchProgrammeResponse get(String slug) {
        return mapper.toResponse(require(slug));
    }

    @Transactional
    @Caching(evict = {
        @CacheEvict(cacheNames = CacheNames.RESEARCH_PROGRAMMES, allEntries = true),
        @CacheEvict(cacheNames = CacheNames.RESEARCH_PROGRAMME, allEntries = true)
    })
    public ResearchProgrammeResponse create(ResearchProgrammeRequest request) {
        if (repository.existsBySlug(request.slug())) {
            throw new DuplicateResourceException(RESOURCE, request.slug());
        }
        return mapper.toResponse(repository.save(mapper.toEntity(request)));
    }

    @Transactional
    @Caching(evict = {
        @CacheEvict(cacheNames = CacheNames.RESEARCH_PROGRAMMES, allEntries = true),
        @CacheEvict(cacheNames = CacheNames.RESEARCH_PROGRAMME, allEntries = true)
    })
    public ResearchProgrammeResponse update(String slug, ResearchProgrammeRequest request) {
        References.requireSameSlug(slug, request.slug());

        ResearchProgramme existing = require(slug);
        mapper.update(request, existing);
        return mapper.toResponse(existing);
    }

    @Transactional
    @Caching(evict = {
        @CacheEvict(cacheNames = CacheNames.RESEARCH_PROGRAMMES, allEntries = true),
        @CacheEvict(cacheNames = CacheNames.RESEARCH_PROGRAMME, allEntries = true)
    })
    public void delete(String slug) {
        repository.delete(require(slug));
    }

    private ResearchProgramme require(String slug) {
        return repository.findBySlug(slug)
                .orElseThrow(() -> new ResourceNotFoundException(RESOURCE, slug));
    }
}
