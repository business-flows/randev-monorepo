package com.randev.business.application.service;

import com.randev.business.application.port.in.BusinessUseCases;
import com.randev.business.domain.model.Business;
import com.randev.business.domain.model.BusinessStatus;
import com.randev.business.domain.repository.BusinessRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

/**
 * Service implementation for Business operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class BusinessService implements BusinessUseCases {

    private final BusinessRepository businessRepository;

    public BusinessService(BusinessRepository businessRepository) {
        this.businessRepository = businessRepository;
    }

    @Override
    public Business createBusiness(CreateBusinessCommand command) {
        Business business = Business.create(command.name(), command.slug(),
                command.description(), command.logo());
        return businessRepository.save(business);
    }

    @Override
    @Transactional(readOnly = true)
    public Business getBusinessById(UUID id) {
        return businessRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Business not found: " + id));
    }

    @Override
    @Transactional(readOnly = true)
    public Business getBusinessBySlug(String slug) {
        return businessRepository.findBySlug(slug)
                .orElseThrow(() -> new RuntimeException("Business not found: " + slug));
    }

    @Override
    public Business updateBusiness(UUID id, UpdateBusinessCommand command) {
        Business business = getBusinessById(id);
        business.updateDetails(command.name(), command.description(), command.logo());
        return businessRepository.save(business);
    }

    @Override
    public Business updateBusinessStatus(UUID id, BusinessStatus status) {
        Business business = getBusinessById(id);
        switch (status) {
            case ACTIVE -> business.activate();
            case SUSPENDED -> business.suspend();
        }
        return businessRepository.save(business);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Business> searchBusinesses(String query) {
        if (query == null || query.isBlank()) {
            return businessRepository.findAll();
        }
        return businessRepository.findByNameContaining(query);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Business> listAll() {
        return businessRepository.findAll();
    }
}
