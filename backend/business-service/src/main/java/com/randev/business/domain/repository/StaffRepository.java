package com.randev.business.domain.repository;

import com.randev.business.domain.model.Staff;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository interface for Staff entity persistence.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface StaffRepository {

    Staff save(Staff staff);
    Optional<Staff> findById(UUID id);
    List<Staff> findByStoreId(UUID storeId);
    void deleteById(UUID id);
}
