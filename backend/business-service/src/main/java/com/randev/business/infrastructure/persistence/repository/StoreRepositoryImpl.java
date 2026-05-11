package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.domain.model.Store;
import com.randev.business.domain.repository.StoreRepository;
import com.randev.business.infrastructure.persistence.mapper.StoreMapper;

import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
public class StoreRepositoryImpl implements StoreRepository {

    private final StoreJpaRepository jpa;
    private final StoreMapper mapper;

    public StoreRepositoryImpl(StoreJpaRepository jpa, StoreMapper mapper) {
        this.jpa = jpa;
        this.mapper = mapper;
    }

    @Override
    public Store save(Store s) {
        return mapper.toDomain(jpa.save(mapper.toEntity(s)));
    }

    @Override
    public Optional<Store> findById(UUID id) {
        return jpa.findById(id).map(mapper::toDomain);
    }

    @Override
    public List<Store> findByBusinessId(UUID businessId) {
        return jpa.findByBusinessId(businessId).stream()
                .map(mapper::toDomain).collect(Collectors.toList());
    }

    @Override
    public void deleteById(UUID id) {
        jpa.deleteById(id);
    }
}
