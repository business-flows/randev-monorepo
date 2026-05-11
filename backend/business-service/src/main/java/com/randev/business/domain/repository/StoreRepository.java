package com.randev.business.domain.repository;

import com.randev.business.domain.model.Store;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository interface for Store entity persistence.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface StoreRepository {

    Store save(Store store);
    Optional<Store> findById(UUID id);
    List<Store> findByBusinessId(UUID businessId);
    void deleteById(UUID id);
}
