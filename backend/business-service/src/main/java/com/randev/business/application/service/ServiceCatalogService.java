package com.randev.business.application.service;

import com.randev.business.application.port.in.ServiceUseCases;
import com.randev.business.domain.model.ServiceEntity;
import com.randev.business.domain.repository.ServiceRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

/**
 * Service implementation for Service catalog operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class ServiceCatalogService implements ServiceUseCases {

    private final ServiceRepository serviceRepository;

    public ServiceCatalogService(ServiceRepository serviceRepository) {
        this.serviceRepository = serviceRepository;
    }

    @Override
    public ServiceEntity addService(AddServiceCommand command) {
        ServiceEntity service = ServiceEntity.create(command.storeId(), command.name(),
                command.description(), command.durationMinutes(), command.price(),
                command.bufferMinutes(), command.category());
        return serviceRepository.save(service);
    }

    @Override
    @Transactional(readOnly = true)
    public ServiceEntity getService(UUID id) {
        return serviceRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Service not found: " + id));
    }

    @Override
    public ServiceEntity updateService(UUID id, UpdateServiceCommand command) {
        ServiceEntity service = getService(id);
        service.updateDetails(command.name(), command.description(),
                command.durationMinutes(), command.price(),
                command.bufferMinutes(), command.category());
        return serviceRepository.save(service);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ServiceEntity> getServicesByStore(UUID storeId) {
        return serviceRepository.findByStoreId(storeId);
    }

    @Override
    public void removeService(UUID id) {
        serviceRepository.deleteById(id);
    }
}
