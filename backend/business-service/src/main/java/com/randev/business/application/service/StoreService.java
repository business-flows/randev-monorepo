package com.randev.business.application.service;

import com.randev.business.application.port.in.StoreUseCases;
import com.randev.business.domain.model.Store;
import com.randev.business.domain.repository.StoreRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

/**
 * Service implementation for Store operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class StoreService implements StoreUseCases {

    private final StoreRepository storeRepository;

    public StoreService(StoreRepository storeRepository) {
        this.storeRepository = storeRepository;
    }

    @Override
    public Store createStore(CreateStoreCommand command) {
        Store store = Store.create(command.businessId(), command.name(),
                command.address(), command.phone(), command.email(), command.timezone());
        return storeRepository.save(store);
    }

    @Override
    @Transactional(readOnly = true)
    public Store getStore(UUID id) {
        return storeRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Store not found: " + id));
    }

    @Override
    public Store updateStore(UUID id, UpdateStoreCommand command) {
        Store store = getStore(id);
        store.updateDetails(command.name(), command.address(), command.phone(),
                command.email(), command.timezone());
        return storeRepository.save(store);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Store> getStoresByBusiness(UUID businessId) {
        return storeRepository.findByBusinessId(businessId);
    }

    @Override
    public void deleteStore(UUID id) {
        storeRepository.deleteById(id);
    }
}
