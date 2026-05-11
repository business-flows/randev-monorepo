package com.randev.business.infrastructure.persistence.repository;

import com.randev.business.domain.model.Staff;
import com.randev.business.domain.repository.StaffRepository;
import com.randev.business.infrastructure.persistence.mapper.StaffMapper;

import org.springframework.stereotype.Component;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
public class StaffRepositoryImpl implements StaffRepository {

    private final StaffJpaRepository jpa;
    private final StaffMapper mapper;

    public StaffRepositoryImpl(StaffJpaRepository jpa, StaffMapper mapper) {
        this.jpa = jpa;
        this.mapper = mapper;
    }

    @Override
    public Staff save(Staff s) { return mapper.toDomain(jpa.save(mapper.toEntity(s))); }

    @Override
    public Optional<Staff> findById(UUID id) { return jpa.findById(id).map(mapper::toDomain); }

    @Override
    public List<Staff> findByStoreId(UUID storeId) {
        return jpa.findByStoreId(storeId).stream().map(mapper::toDomain).collect(Collectors.toList());
    }

    @Override
    public void deleteById(UUID id) { jpa.deleteById(id); }
}
