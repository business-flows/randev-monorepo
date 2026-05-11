package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.domain.model.Business;
import com.randev.business.domain.repository.BusinessRepository;
import com.randev.business.infrastructure.persistence.mapper.BusinessMapper;

import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
public class BusinessRepositoryImpl implements BusinessRepository {

    private final BusinessJpaRepository jpa;
    private final BusinessMapper mapper;

    public BusinessRepositoryImpl(BusinessJpaRepository jpa, BusinessMapper mapper) {
        this.jpa = jpa;
        this.mapper = mapper;
    }

    @Override
    public Business save(Business b) {
        return mapper.toDomain(jpa.save(mapper.toEntity(b)));
    }

    @Override
    public Optional<Business> findById(UUID id) {
        return jpa.findById(id).map(mapper::toDomain);
    }

    @Override
    public Optional<Business> findBySlug(String slug) {
        return jpa.findBySlug(slug).map(mapper::toDomain);
    }

    @Override
    public List<Business> findAll() {
        return jpa.findAll().stream().map(mapper::toDomain).collect(Collectors.toList());
    }

    @Override
    public List<Business> findByNameContaining(String name) {
        return jpa.findByNameContainingIgnoreCase(name).stream()
                .map(mapper::toDomain).collect(Collectors.toList());
    }

    @Override
    public List<Business> findByStatus(String status) {
        return jpa.findByStatus(com.randev.business.domain.model.BusinessStatus.valueOf(status))
                .stream().map(mapper::toDomain).collect(Collectors.toList());
    }

    @Override
    public void deleteById(UUID id) {
        jpa.deleteById(id);
    }
}
