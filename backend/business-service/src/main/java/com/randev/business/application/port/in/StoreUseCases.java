package com.randev.business.application.port.in;

import com.randev.business.domain.model.Store;

import java.util.List;
import java.util.UUID;

/**
 * Inbound port for Store operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface StoreUseCases {

    Store createStore(CreateStoreCommand command);
    Store updateStore(UUID id, UpdateStoreCommand command);
    Store getStore(UUID id);
    List<Store> getStoresByBusiness(UUID businessId);
    void deleteStore(UUID id);

    record CreateStoreCommand(UUID businessId, String name, String address,
                               String phone, String email, String timezone) {}
    record UpdateStoreCommand(String name, String address, String phone,
                               String email, String timezone) {}
}
