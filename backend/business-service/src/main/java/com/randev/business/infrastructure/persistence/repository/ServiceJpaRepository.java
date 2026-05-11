package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.infrastructure.persistence.entity.ServiceCatalogEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface ServiceJpaRepository extends JpaRepository<ServiceCatalogEntity, UUID> {
    List<ServiceCatalogEntity> findByStoreId(UUID storeId);
}
