package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.domain.model.ServiceEntity;
import com.randev.business.domain.repository.ServiceRepository;
import com.randev.business.infrastructure.persistence.mapper.ServiceMapper;

import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
public class ServiceRepositoryImpl implements ServiceRepository {

    private final ServiceJpaRepository jpa;
    private final ServiceMapper mapper;

    public ServiceRepositoryImpl(ServiceJpaRepository jpa, ServiceMapper mapper) {
        this.jpa = jpa;
        this.mapper = mapper;
    }

    @Override
    public ServiceEntity save(ServiceEntity s) { return mapper.toDomain(jpa.save(mapper.toEntity(s))); }

    @Override
    public Optional<ServiceEntity> findById(UUID id) { return jpa.findById(id).map(mapper::toDomain); }

    @Override
    public List<ServiceEntity> findByStoreId(UUID storeId) {
        return jpa.findByStoreId(storeId).stream().map(mapper::toDomain).collect(Collectors.toList());
    }

    @Override
    public void deleteById(UUID id) { jpa.deleteById(id); }
}
