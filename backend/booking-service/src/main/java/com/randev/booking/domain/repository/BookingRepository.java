package com.randev.booking.domain.repository;

import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingStatus;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

/**
 * Repository interface for Booking aggregate persistence.
 * Part of the domain layer — infrastructure-agnostic contract.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
public interface BookingRepository {

    /**
     * Saves a booking (create or update).
     *
     * @param booking the booking to persist
     * @return the persisted booking
     */
    Booking save(Booking booking);

    /**
     * Finds a booking by its unique identifier.
     *
     * @param id the booking id
     * @return optional containing the booking if found
     */
    Optional<Booking> findById(UUID id);

    /**
     * Finds all bookings for a store within a time range.
     *
     * @param storeId   the store id
     * @param startTime range start (inclusive)
     * @param endTime   range end (inclusive)
     * @return list of bookings
     */
    List<Booking> findByStoreAndTimeRange(UUID storeId, LocalDateTime startTime, LocalDateTime endTime);

    /**
     * Finds all bookings for a staff member within a time range.
     *
     * @param staffId   the staff member id
     * @param startTime range start (inclusive)
     * @param endTime   range end (inclusive)
     * @return list of bookings
     */
    List<Booking> findByStaffAndTimeRange(UUID staffId, LocalDateTime startTime, LocalDateTime endTime);

    /**
     * Finds all bookings for a client.
     *
     * @param clientId the client id
     * @return list of bookings ordered by start time descending
     */
    List<Booking> findByClientId(UUID clientId);

    /**
     * Finds bookings by status.
     *
     * @param storeId the store id
     * @param status  the booking status
     * @return list of bookings
     */
    List<Booking> findByStoreAndStatus(UUID storeId, BookingStatus status);

    /**
     * Checks if a staff member has any overlapping confirmed bookings.
     *
     * @param staffId   the staff member id
     * @param startTime the proposed start time
     * @param endTime   the proposed end time
     * @return true if an overlapping confirmed/pending booking exists
     */
    boolean hasOverlappingBooking(UUID staffId, LocalDateTime startTime, LocalDateTime endTime);

    /**
     * Finds overlapping bookings for a staff member (excluding a specific booking).
     * Used during rescheduling to avoid self-conflict.
     *
     * @param staffId   the staff member id
     * @param startTime the start time
     * @param endTime   the end time
     * @param excludeId the booking id to exclude from check
     * @return list of overlapping bookings
     */
    List<Booking> findOverlapping(UUID staffId, LocalDateTime startTime,
                                   LocalDateTime endTime, UUID excludeId);

    /**
     * Deletes a booking by id.
     *
     * @param id the booking id
     */
    void deleteById(UUID id);

    /**
     * Counts bookings for a store.
     *
     * @param storeId the store id
     * @return total count
     */
    long countByStoreId(UUID storeId);
}
