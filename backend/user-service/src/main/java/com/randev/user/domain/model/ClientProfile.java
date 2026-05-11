package com.randev.user.domain.model;

import java.util.*;

/**
 * Client profile value object with preferences and favorite stores.
 * @author Randev Platform Team
 * @since 1.0.0
 */
public record ClientProfile(UUID userId, String preferences, List<UUID> favoriteStoreIds) {
    public ClientProfile {
        Objects.requireNonNull(userId, "userId must not be null");
        if (favoriteStoreIds == null) favoriteStoreIds = List.of();
    }
    public static ClientProfile empty(UUID userId) {
        return new ClientProfile(userId, "{}", new ArrayList<>());
    }
    public ClientProfile addFavoriteStore(UUID storeId) {
        List<UUID> updated = new ArrayList<>(favoriteStoreIds);
        if (!updated.contains(storeId)) updated.add(storeId);
        return new ClientProfile(userId, preferences, updated);
    }
}
