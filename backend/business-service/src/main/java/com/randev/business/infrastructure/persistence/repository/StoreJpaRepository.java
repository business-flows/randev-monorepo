package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.infrastructure.persistence.entity.StoreEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.UUID;

@Repository
public interface StoreJpaRepository extends JpaRepository<StoreEntity, UUID> {
    List<StoreEntity> findByBusinessId(UUID businessId);
}
