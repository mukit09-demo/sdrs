package com.banyan.lab.sdrs.repository;

import com.banyan.lab.sdrs.entity.TrainingCourse;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface TrainingCourseRepository extends JpaRepository<TrainingCourse, Long> {

    Optional<TrainingCourse> findBySlug(String slug);

    boolean existsBySlug(String slug);
}
