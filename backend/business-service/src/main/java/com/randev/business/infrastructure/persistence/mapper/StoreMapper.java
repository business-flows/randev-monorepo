package com.randev.business.infrastructure.persistence.mapper;

import com.randev.business.domain.model.Store;
import com.randev.business.infrastructure.persistence.entity.StoreEntity;

import org.springframework.stereotype.Component;

@Component
public class StoreMapper {

    public Store toDomain(StoreEntity e) {
        if (e == null) return null;
        return Store.reconstruct(e.getId(), e.getBusinessId(), e.getName(),
                e.getAddress(), e.getPhone(), e.getEmail(), e.getTimezone(),
                e.getSettings(), e.getCreatedAt(), e.getUpdatedAt());
    }

    public StoreEntity toEntity(Store d) {
        if (d == null) return null;
        StoreEntity e = new StoreEntity();
        e.setId(d.getId());
        e.setBusinessId(d.getBusinessId());
        e.setName(d.getName());
        e.setAddress(d.getAddress());
        e.setPhone(d.getPhone());
        e.setEmail(d.getEmail());
        e.setTimezone(d.getTimezone());
        e.setSettings(d.getSettings());
        e.setCreatedAt(d.getCreatedAt());
        e.setUpdatedAt(d.getUpdatedAt());
        return e;
    }
}
