package com.randev.user.infrastructure.persistence.repository;

import com.randev.user.domain.model.User;
import com.randev.user.domain.repository.UserRepository;
import com.randev.user.infrastructure.persistence.mapper.UserMapper;
import org.springframework.stereotype.Component;
import java.util.*;
import java.util.stream.Collectors;

@Component
public class UserRepositoryImpl implements UserRepository {
    private final UserJpaRepository jpa;
    private final UserMapper mapper;
    public UserRepositoryImpl(UserJpaRepository jpa, UserMapper mapper) { this.jpa = jpa; this.mapper = mapper; }
    @Override public User save(User u) { return mapper.toDomain(jpa.save(mapper.toEntity(u))); }
    @Override public Optional<User> findById(UUID id) { return jpa.findById(id).map(mapper::toDomain); }
    @Override public Optional<User> findByEmail(String email) { return jpa.findByEmail(email).map(mapper::toDomain); }
    @Override public List<User> searchByName(String query) { return jpa.searchByName(query).stream().map(mapper::toDomain).collect(Collectors.toList()); }
    @Override public void deleteById(UUID id) { jpa.deleteById(id); }
}
