package com.randev.business.domain.repository;

import com.randev.business.domain.model.Business;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository interface for Business aggregate persistence.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface BusinessRepository {

    Business save(Business business);
    Optional<Business> findById(UUID id);
    Optional<Business> findBySlug(String slug);
    List<Business> findAll();
    List<Business> findByNameContaining(String name);
    List<Business> findByStatus(String status);
    void deleteById(UUID id);
}
