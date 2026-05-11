package com.randev.business.infrastructure.persistence.mapper;

import com.randev.business.domain.model.Staff;
import com.randev.business.infrastructure.persistence.entity.StaffEntity;

import org.springframework.stereotype.Component;

@Component
public class StaffMapper {

    public Staff toDomain(StaffEntity e) {
        if (e == null) return null;
        return Staff.reconstruct(e.getId(), e.getStoreId(), e.getName(),
                e.getEmail(), e.getPhone(), e.getRole(), e.getAvatar(),
                e.getBio(), e.getCreatedAt(), e.getUpdatedAt());
    }

    public StaffEntity toEntity(Staff d) {
        if (d == null) return null;
        StaffEntity e = new StaffEntity();
        e.setId(d.getId());
        e.setStoreId(d.getStoreId());
        e.setName(d.getName());
        e.setEmail(d.getEmail());
        e.setPhone(d.getPhone());
        e.setRole(d.getRole());
        e.setAvatar(d.getAvatar());
        e.setBio(d.getBio());
        e.setCreatedAt(d.getCreatedAt());
        e.setUpdatedAt(d.getUpdatedAt());
        return e;
    }
}
