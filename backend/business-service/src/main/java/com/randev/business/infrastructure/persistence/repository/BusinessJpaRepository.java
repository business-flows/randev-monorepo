package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.domain.model.BusinessStatus;
import com.randev.business.infrastructure.persistence.entity.BusinessEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface BusinessJpaRepository extends JpaRepository<BusinessEntity, UUID> {
    Optional<BusinessEntity> findBySlug(String slug);
    List<BusinessEntity> findByNameContainingIgnoreCase(String name);
    List<BusinessEntity> findByStatus(BusinessStatus status);
}
