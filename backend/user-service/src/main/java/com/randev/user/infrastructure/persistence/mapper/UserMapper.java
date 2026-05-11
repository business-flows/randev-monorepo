package com.randev.user.infrastructure.persistence.mapper;

import com.randev.user.domain.model.User;
import com.randev.user.infrastructure.persistence.entity.UserEntity;
import org.springframework.stereotype.Component;

@Component
public class UserMapper {
    public User toDomain(UserEntity e) {
        if (e == null) return null;
        return User.reconstruct(e.getId(), e.getEmail(), e.getPhone(), e.getFirstName(),
                e.getLastName(), e.getAvatar(), e.getRole(), e.getStatus(),
                e.getCreatedAt(), e.getUpdatedAt());
    }
    public UserEntity toEntity(User d) {
        if (d == null) return null;
        UserEntity e = new UserEntity();
        e.setId(d.getId()); e.setEmail(d.getEmail()); e.setPhone(d.getPhone());
        e.setFirstName(d.getFirstName()); e.setLastName(d.getLastName());
        e.setAvatar(d.getAvatar()); e.setRole(d.getRole()); e.setStatus(d.getStatus());
        e.setCreatedAt(d.getCreatedAt()); e.setUpdatedAt(d.getUpdatedAt());
        return e;
    }
}
