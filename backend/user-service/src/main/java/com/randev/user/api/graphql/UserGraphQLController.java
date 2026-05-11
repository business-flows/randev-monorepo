package com.randev.user.api.graphql;

import com.randev.user.application.port.in.UserUseCases;
import com.randev.user.domain.model.User;
import com.randev.user.domain.model.UserRole;
import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.stereotype.Controller;
import java.util.List;
import java.util.UUID;

@Controller
public class UserGraphQLController {
    private final UserUseCases userUseCases;
    public UserGraphQLController(UserUseCases userUseCases) { this.userUseCases = userUseCases; }

    @QueryMapping public User user(@Argument UUID id) { return userUseCases.getUser(id); }
    @QueryMapping public User me(@Argument UUID id) { return userUseCases.getUser(id); }
    @QueryMapping public List<User> users(@Argument String query) { return userUseCases.searchUsers(query); }

    @MutationMapping public User register(@Argument String email, @Argument String phone, @Argument String firstName, @Argument String lastName, @Argument UserRole role) {
        return userUseCases.register(new UserUseCases.RegisterCommand(email, phone, firstName, lastName, role));
    }
    @MutationMapping public User updateProfile(@Argument UUID id, @Argument String firstName, @Argument String lastName, @Argument String phone, @Argument String avatar) {
        return userUseCases.updateProfile(id, new UserUseCases.UpdateProfileCommand(firstName, lastName, phone, avatar));
    }
    @MutationMapping public User assignRole(@Argument UUID id, @Argument UserRole role) {
        return userUseCases.assignRole(id, role);
    }
}
