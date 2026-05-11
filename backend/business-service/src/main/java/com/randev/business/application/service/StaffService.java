package com.randev.business.application.service;

import com.randev.business.application.port.in.StaffUseCases;
import com.randev.business.domain.model.Staff;
import com.randev.business.domain.repository.StaffRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.UUID;

/**
 * Service implementation for Staff operations.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional
public class StaffService implements StaffUseCases {

    private final StaffRepository staffRepository;

    public StaffService(StaffRepository staffRepository) {
        this.staffRepository = staffRepository;
    }

    @Override
    public Staff addStaff(AddStaffCommand command) {
        Staff staff = Staff.create(command.storeId(), command.name(),
                command.email(), command.phone(), command.role());
        return staffRepository.save(staff);
    }

    @Override
    @Transactional(readOnly = true)
    public Staff getStaff(UUID id) {
        return staffRepository.findById(id)
                .orElseThrow(() -> new RuntimeException("Staff not found: " + id));
    }

    @Override
    public Staff updateStaff(UUID id, UpdateStaffCommand command) {
        Staff staff = getStaff(id);
        staff.updateDetails(command.name(), command.email(), command.phone(),
                command.role(), command.bio());
        return staffRepository.save(staff);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Staff> getStaffByStore(UUID storeId) {
        return staffRepository.findByStoreId(storeId);
    }

    @Override
    public void removeStaff(UUID id) {
        staffRepository.deleteById(id);
    }
}
