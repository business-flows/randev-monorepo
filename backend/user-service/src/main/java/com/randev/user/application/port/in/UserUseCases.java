package com.randev.user.application.port.in;

import com.randev.user.domain.model.User;
import com.randev.user.domain.model.UserRole;
import com.randev.user.domain.model.ClientProfile;
import java.util.*;

public interface UserUseCases {
    User register(RegisterCommand cmd);
    User getUser(UUID id);
    User getByEmail(String email);
    User updateProfile(UUID id, UpdateProfileCommand cmd);
    List<User> searchUsers(String query);
    User assignRole(UUID id, UserRole role);

    record RegisterCommand(String email, String phone, String firstName, String lastName, UserRole role) {}
    record UpdateProfileCommand(String firstName, String lastName, String phone, String avatar) {}
}
