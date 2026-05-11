package com.randev.user.domain.repository;

import com.randev.user.domain.model.User;
import java.util.*;

public interface UserRepository {
    User save(User user);
    Optional<User> findById(UUID id);
    Optional<User> findByEmail(String email);
    List<User> searchByName(String query);
    void deleteById(UUID id);
}
