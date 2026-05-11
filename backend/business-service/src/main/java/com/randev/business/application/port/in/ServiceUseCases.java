package com.randev.business.application.port.in;

import com.randev.business.domain.model.ServiceCategory;
import com.randev.business.domain.model.ServiceEntity;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

/**
 * Inbound port for Service operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface ServiceUseCases {

    ServiceEntity addService(AddServiceCommand command);
    ServiceEntity updateService(UUID id, UpdateServiceCommand command);
    ServiceEntity getService(UUID id);
    List<ServiceEntity> getServicesByStore(UUID storeId);
    void removeService(UUID id);

    record AddServiceCommand(UUID storeId, String name, String description,
                              int durationMinutes, BigDecimal price,
                              int bufferMinutes, ServiceCategory category) {}
    record UpdateServiceCommand(String name, String description, int durationMinutes,
                                 BigDecimal price, int bufferMinutes, ServiceCategory category) {}
}
