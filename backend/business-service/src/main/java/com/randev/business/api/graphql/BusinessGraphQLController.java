package com.randev.business.api.graphql;

import com.randev.business.application.port.in.BusinessUseCases;
import com.randev.business.application.port.in.ServiceUseCases;
import com.randev.business.application.port.in.StaffUseCases;
import com.randev.business.application.port.in.StoreUseCases;
import com.randev.business.domain.model.*;

import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.stereotype.Controller;

import java.util.List;
import java.util.UUID;

@Controller
public class BusinessGraphQLController {

    private final BusinessUseCases businessUseCases;
    private final StoreUseCases storeUseCases;
    private final StaffUseCases staffUseCases;
    private final ServiceUseCases serviceUseCases;

    public BusinessGraphQLController(BusinessUseCases businessUseCases,
                                      StoreUseCases storeUseCases,
                                      StaffUseCases staffUseCases,
                                      ServiceUseCases serviceUseCases) {
        this.businessUseCases = businessUseCases;
        this.storeUseCases = storeUseCases;
        this.staffUseCases = staffUseCases;
        this.serviceUseCases = serviceUseCases;
    }

    // --- Queries ---

    @QueryMapping
    public List<Business> businesses() {
        return businessUseCases.listAll();
    }

    @QueryMapping
    public Business business(@Argument UUID id) {
        return businessUseCases.getBusinessById(id);
    }

    @QueryMapping
    public Business businessBySlug(@Argument String slug) {
        return businessUseCases.getBusinessBySlug(slug);
    }

    @QueryMapping
    public List<Business> searchBusinesses(@Argument String query) {
        return businessUseCases.searchBusinesses(query);
    }

    @QueryMapping
    public List<Store> stores(@Argument UUID businessId) {
        return storeUseCases.getStoresByBusiness(businessId);
    }

    @QueryMapping
    public Store store(@Argument UUID id) {
        return storeUseCases.getStore(id);
    }

    @QueryMapping
    public List<Staff> staff(@Argument UUID storeId) {
        return staffUseCases.getStaffByStore(storeId);
    }

    @QueryMapping
    public List<ServiceEntity> services(@Argument UUID storeId) {
        return serviceUseCases.getServicesByStore(storeId);
    }

    // --- Mutations ---

    @MutationMapping
    public Business createBusiness(@Argument String name, @Argument String slug,
                                    @Argument String description, @Argument String logo) {
        return businessUseCases.createBusiness(
                new BusinessUseCases.CreateBusinessCommand(name, slug, description, logo));
    }

    @MutationMapping
    public Business updateBusiness(@Argument UUID id, @Argument String name,
                                    @Argument String description, @Argument String logo) {
        return businessUseCases.updateBusiness(id,
                new BusinessUseCases.UpdateBusinessCommand(name, description, logo));
    }

    @MutationMapping
    public Business updateBusinessStatus(@Argument UUID id, @Argument BusinessStatus status) {
        return businessUseCases.updateBusinessStatus(id, status);
    }

    @MutationMapping
    public Store createStore(@Argument UUID businessId, @Argument String name,
                              @Argument String address, @Argument String phone,
                              @Argument String email, @Argument String timezone) {
        return storeUseCases.createStore(
                new StoreUseCases.CreateStoreCommand(businessId, name, address, phone, email, timezone));
    }

    @MutationMapping
    public Staff addStaff(@Argument UUID storeId, @Argument String name,
                           @Argument String email, @Argument String phone, @Argument StaffRole role) {
        return staffUseCases.addStaff(
                new StaffUseCases.AddStaffCommand(storeId, name, email, phone, role));
    }

    @MutationMapping
    public ServiceEntity addService(@Argument UUID storeId, @Argument String name,
                                     @Argument String description, @Argument int durationMinutes,
                                     @Argument java.math.BigDecimal price, @Argument int bufferMinutes,
                                     @Argument ServiceCategory category) {
        return serviceUseCases.addService(
                new ServiceUseCases.AddServiceCommand(storeId, name, description,
                        durationMinutes, price, bufferMinutes, category));
    }
}
