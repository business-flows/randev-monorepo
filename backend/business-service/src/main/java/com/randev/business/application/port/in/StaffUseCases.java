package com.randev.business.application.port.in;

import com.randev.business.domain.model.Staff;
import com.randev.business.domain.model.StaffRole;

import java.util.List;
import java.util.UUID;

/**
 * Inbound port for Staff operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface StaffUseCases {

    Staff addStaff(AddStaffCommand command);
    Staff updateStaff(UUID id, UpdateStaffCommand command);
    Staff getStaff(UUID id);
    List<Staff> getStaffByStore(UUID storeId);
    void removeStaff(UUID id);

    record AddStaffCommand(UUID storeId, String name, String email, String phone, StaffRole role) {}
    record UpdateStaffCommand(String name, String email, String phone, StaffRole role, String bio) {}
}
