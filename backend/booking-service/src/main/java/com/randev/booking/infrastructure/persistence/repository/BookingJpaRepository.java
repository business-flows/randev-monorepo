package com.randev.booking.infrastructure.persistence.repository;

import com.randev.booking.domain.model.BookingStatus;
import com.randev.booking.infrastructure.persistence.entity.BookingEntity;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

/**
 * Spring Data JPA repository for BookingEntity.
 * Provides basic CRUD and custom query methods.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Repository
public interface BookingJpaRepository extends JpaRepository<BookingEntity, UUID> {

    @Query("SELECT b FROM BookingEntity b WHERE b.storeId = :storeId " +
           "AND b.startTime >= :startTime AND b.startTime <= :endTime " +
           "ORDER BY b.startTime")
    List<BookingEntity> findByStoreAndTimeRange(
            @Param("storeId") UUID storeId,
            @Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime);

    @Query("SELECT b FROM BookingEntity b WHERE b.staffId = :staffId " +
           "AND b.startTime >= :startTime AND b.startTime <= :endTime " +
           "ORDER BY b.startTime")
    List<BookingEntity> findByStaffAndTimeRange(
            @Param("staffId") UUID staffId,
            @Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime);

    @Query("SELECT b FROM BookingEntity b WHERE b.clientId = :clientId ORDER BY b.startTime DESC")
    List<BookingEntity> findByClientId(@Param("clientId") UUID clientId);

    @Query("SELECT b FROM BookingEntity b WHERE b.storeId = :storeId AND b.status = :status")
    List<BookingEntity> findByStoreAndStatus(
            @Param("storeId") UUID storeId,
            @Param("status") BookingStatus status);

    @Query("SELECT COUNT(b) > 0 FROM BookingEntity b WHERE b.staffId = :staffId " +
           "AND b.status IN ('PENDING', 'CONFIRMED') " +
           "AND b.startTime < :endTime AND b.endTime > :startTime")
    boolean hasOverlappingBooking(
            @Param("staffId") UUID staffId,
            @Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime);

    @Query("SELECT b FROM BookingEntity b WHERE b.staffId = :staffId " +
           "AND b.status IN ('PENDING', 'CONFIRMED') " +
           "AND b.startTime < :endTime AND b.endTime > :startTime " +
           "AND b.id <> :excludeId")
    List<BookingEntity> findOverlapping(
            @Param("staffId") UUID staffId,
            @Param("startTime") LocalDateTime startTime,
            @Param("endTime") LocalDateTime endTime,
            @Param("excludeId") UUID excludeId);

    long countByStoreId(UUID storeId);
}
