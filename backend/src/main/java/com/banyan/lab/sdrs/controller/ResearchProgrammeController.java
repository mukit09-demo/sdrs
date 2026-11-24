package com.banyan.lab.sdrs.controller;

import com.banyan.lab.sdrs.dto.ResearchProgrammeRequest;
import com.banyan.lab.sdrs.dto.ResearchProgrammeResponse;
import com.banyan.lab.sdrs.service.ResearchProgrammeService;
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
@RequestMapping("/api/research-programmes")
@RequiredArgsConstructor
public class ResearchProgrammeController {

    private final ResearchProgrammeService service;

    @GetMapping
    public List<ResearchProgrammeResponse> list() {
        return service.list();
    }

    @GetMapping("/{slug}")
    public ResearchProgrammeResponse get(@PathVariable String slug) {
        return service.get(slug);
    }

    @PostMapping
    public ResponseEntity<ResearchProgrammeResponse> create(
            @Valid @RequestBody ResearchProgrammeRequest request) {
        ResearchProgrammeResponse created = service.create(request);
        return ResponseEntity.created(URI.create("/api/research-programmes/" + created.slug())).body(created);
    }

    @PutMapping("/{slug}")
    public ResponseEntity<Void> update(
            @PathVariable String slug, @Valid @RequestBody ResearchProgrammeRequest request) {
        service.update(slug, request);
        return ResponseEntity.noContent().build();
    }

    @DeleteMapping("/{slug}")
    public ResponseEntity<Void> delete(@PathVariable String slug) {
        service.delete(slug);
        return ResponseEntity.noContent().build();
    }
}
