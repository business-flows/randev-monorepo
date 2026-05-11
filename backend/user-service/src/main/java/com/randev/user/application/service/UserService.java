package com.randev.user.application.service;

import com.randev.user.application.port.in.UserUseCases;
import com.randev.user.domain.model.User;
import com.randev.user.domain.model.UserRole;
import com.randev.user.domain.repository.UserRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import java.util.*;

@Service
@Transactional
public class UserService implements UserUseCases {
    private final UserRepository userRepository;
    public UserService(UserRepository userRepository) { this.userRepository = userRepository; }

    @Override public User register(RegisterCommand cmd) {
        return userRepository.save(User.create(cmd.email(), cmd.phone(), cmd.firstName(), cmd.lastName(), cmd.role()));
    }
    @Override @Transactional(readOnly = true) public User getUser(UUID id) {
        return userRepository.findById(id).orElseThrow(() -> new RuntimeException("User not found: " + id));
    }
    @Override @Transactional(readOnly = true) public User getByEmail(String email) {
        return userRepository.findByEmail(email).orElseThrow(() -> new RuntimeException("User not found: " + email));
    }
    @Override public User updateProfile(UUID id, UpdateProfileCommand cmd) {
        User user = getUser(id);
        user.updateProfile(cmd.firstName(), cmd.lastName(), cmd.phone(), cmd.avatar());
        return userRepository.save(user);
    }
    @Override @Transactional(readOnly = true) public List<User> searchUsers(String query) {
        return query == null || query.isBlank() ? List.of() : userRepository.searchByName(query);
    }
    @Override public User assignRole(UUID id, UserRole role) {
        User user = getUser(id);
        user.assignRole(role);
        return userRepository.save(user);
    }
}
