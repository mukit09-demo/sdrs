package com.banyan.lab.sdrs.service;

import com.banyan.lab.sdrs.config.CacheNames;
import com.banyan.lab.sdrs.dto.TrainingCourseRequest;
import com.banyan.lab.sdrs.dto.TrainingCourseResponse;
import com.banyan.lab.sdrs.entity.TrainingCourse;
import com.banyan.lab.sdrs.exception.DuplicateResourceException;
import com.banyan.lab.sdrs.exception.ResourceNotFoundException;
import com.banyan.lab.sdrs.mapper.TrainingCourseMapper;
import com.banyan.lab.sdrs.repository.TrainingCourseRepository;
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
public class TrainingCourseService {

    private static final String RESOURCE = "training course";

    private static final Sort ORDER = Sort.by("id");

    private final TrainingCourseRepository repository;
    private final TrainingCourseMapper mapper;

    @Cacheable(cacheNames = CacheNames.TRAINING_COURSES, key = "'all'")
    public List<TrainingCourseResponse> list() {
        return mapper.toResponses(repository.findAll(ORDER));
    }

    @Cacheable(cacheNames = CacheNames.TRAINING_COURSE, key = "#slug")
    public TrainingCourseResponse get(String slug) {
        return mapper.toResponse(require(slug));
    }

    @Transactional
    @Caching(evict = {
        @CacheEvict(cacheNames = CacheNames.TRAINING_COURSES, allEntries = true),
        @CacheEvict(cacheNames = CacheNames.TRAINING_COURSE, allEntries = true)
    })
    public TrainingCourseResponse create(TrainingCourseRequest request) {
        if (repository.existsBySlug(request.slug())) {
            throw new DuplicateResourceException(RESOURCE, request.slug());
        }
        return mapper.toResponse(repository.save(mapper.toEntity(request)));
    }

    @Transactional
    @Caching(evict = {
        @CacheEvict(cacheNames = CacheNames.TRAINING_COURSES, allEntries = true),
        @CacheEvict(cacheNames = CacheNames.TRAINING_COURSE, allEntries = true)
    })
    public TrainingCourseResponse update(String slug, TrainingCourseRequest request) {
        References.requireSameSlug(slug, request.slug());

        TrainingCourse existing = require(slug);
        mapper.update(request, existing);
        return mapper.toResponse(existing);
    }

    @Transactional
    @Caching(evict = {
        @CacheEvict(cacheNames = CacheNames.TRAINING_COURSES, allEntries = true),
        @CacheEvict(cacheNames = CacheNames.TRAINING_COURSE, allEntries = true)
    })
    public void delete(String slug) {
        repository.delete(require(slug));
    }

    private TrainingCourse require(String slug) {
        return repository.findBySlug(slug)
                .orElseThrow(() -> new ResourceNotFoundException(RESOURCE, slug));
    }
}
