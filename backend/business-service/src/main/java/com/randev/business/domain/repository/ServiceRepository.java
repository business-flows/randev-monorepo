package com.randev.business.domain.repository;

import com.randev.business.domain.model.ServiceEntity;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository interface for Service entity persistence.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface ServiceRepository {

    ServiceEntity save(ServiceEntity service);
    Optional<ServiceEntity> findById(UUID id);
    List<ServiceEntity> findByStoreId(UUID storeId);
    void deleteById(UUID id);
}
