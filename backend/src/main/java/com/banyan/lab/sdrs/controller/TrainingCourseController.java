package com.banyan.lab.sdrs.controller;

import com.banyan.lab.sdrs.dto.TrainingCourseRequest;
import com.banyan.lab.sdrs.dto.TrainingCourseResponse;
import com.banyan.lab.sdrs.service.TrainingCourseService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.List;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/training-courses")
@RequiredArgsConstructor
public class TrainingCourseController {

    private final TrainingCourseService service;

    @GetMapping
    public List<TrainingCourseResponse> list() {
        return service.list();
    }

    @GetMapping("/{slug}")
    public TrainingCourseResponse get(@PathVariable String slug) {
        return service.get(slug);
    }

    @PostMapping
    public ResponseEntity<TrainingCourseResponse> create(
            @Valid @RequestBody TrainingCourseRequest request) {
        TrainingCourseResponse created = service.create(request);
        return ResponseEntity.created(URI.create("/api/training-courses/" + created.slug())).body(created);
    }

    @PutMapping("/{slug}")
    public ResponseEntity<Void> update(
            @PathVariable String slug, @Valid @RequestBody TrainingCourseRequest request) {
        service.update(slug, request);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{slug}")
    public ResponseEntity<Void> delete(@PathVariable String slug) {
        service.delete(slug);
        return ResponseEntity.noContent().build();
    }
}
