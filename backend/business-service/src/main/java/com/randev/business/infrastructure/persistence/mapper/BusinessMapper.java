package com.randev.business.infrastructure.persistence.mapper;

import com.randev.business.domain.model.Business;
import com.randev.business.domain.model.BusinessStatus;
import com.randev.business.infrastructure.persistence.entity.BusinessEntity;

import org.springframework.stereotype.Component;

@Component
public class BusinessMapper {

    public Business toDomain(BusinessEntity e) {
        if (e == null) return null;
        return Business.reconstruct(e.getId(), e.getName(), e.getSlug(),
                e.getDescription(), e.getLogo(), e.getStatus(),
                e.getCreatedAt(), e.getUpdatedAt());
    }

    public BusinessEntity toEntity(Business d) {
        if (d == null) return null;
        BusinessEntity e = new BusinessEntity();
        e.setId(d.getId());
        e.setName(d.getName());
        e.setSlug(d.getSlug());
        e.setDescription(d.getDescription());
        e.setLogo(d.getLogo());
        e.setStatus(d.getStatus());
        e.setCreatedAt(d.getCreatedAt());
        e.setUpdatedAt(d.getUpdatedAt());
        return e;
    }
}
