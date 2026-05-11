package com.randev.business.application.port.in;

import com.randev.business.domain.model.Business;
import com.randev.business.domain.model.BusinessStatus;

import java.util.List;
import java.util.UUID;

/**
 * Inbound port for Business operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface BusinessUseCases {

    Business createBusiness(CreateBusinessCommand command);
    Business updateBusiness(UUID id, UpdateBusinessCommand command);
    Business getBusinessById(UUID id);
    Business getBusinessBySlug(String slug);
    List<Business> searchBusinesses(String query);
    Business updateBusinessStatus(UUID id, BusinessStatus status);
    List<Business> listAll();

    record CreateBusinessCommand(String name, String slug, String description, String logo) {}
    record UpdateBusinessCommand(String name, String description, String logo) {}
}
