package com.banyan.lab.sdrs.repository;

import com.banyan.lab.sdrs.entity.ResearchProgramme;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface ResearchProgrammeRepository extends JpaRepository<ResearchProgramme, Long> {

    Optional<ResearchProgramme> findBySlug(String slug);

    boolean existsBySlug(String slug);
}
