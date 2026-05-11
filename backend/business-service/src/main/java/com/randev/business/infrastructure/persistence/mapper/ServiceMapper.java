package com.randev.business.infrastructure.persistence.mapper;

import com.randev.business.domain.model.ServiceEntity;
import com.randev.business.infrastructure.persistence.entity.ServiceCatalogEntity;

import org.springframework.stereotype.Component;

@Component
public class ServiceMapper {

    public ServiceEntity toDomain(ServiceCatalogEntity e) {
        if (e == null) return null;
        return ServiceEntity.reconstruct(e.getId(), e.getStoreId(), e.getName(),
                e.getDescription(), e.getDurationMinutes(), e.getPrice(),
                e.getBufferMinutes(), e.getCategory(),
                e.getCreatedAt(), e.getUpdatedAt());
    }

    public ServiceCatalogEntity toEntity(ServiceEntity d) {
        if (d == null) return null;
        ServiceCatalogEntity e = new ServiceCatalogEntity();
        e.setId(d.getId());
        e.setStoreId(d.getStoreId());
        e.setName(d.getName());
        e.setDescription(d.getDescription());
        e.setDurationMinutes(d.getDurationMinutes());
        e.setPrice(d.getPrice());
        e.setBufferMinutes(d.getBufferMinutes());
        e.setCategory(d.getCategory());
        e.setCreatedAt(d.getCreatedAt());
        e.setUpdatedAt(d.getUpdatedAt());
        return e;
    }
}
