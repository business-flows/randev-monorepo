package com.randev.booking.infrastructure.persistence.repository;

import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingStatus;
import com.randev.booking.domain.repository.BookingRepository;
import com.randev.booking.infrastructure.persistence.entity.BookingEntity;
import com.randev.booking.infrastructure.persistence.mapper.BookingMapper;

import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;

/**
 * Implementation of the {@link BookingRepository} domain interface.
 * Adapts the Spring Data JPA repository to the domain repository contract.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Component
public class BookingRepositoryImpl implements BookingRepository {

    private final BookingJpaRepository jpaRepository;
    private final BookingMapper mapper;

    public BookingRepositoryImpl(BookingJpaRepository jpaRepository, BookingMapper mapper) {
        this.jpaRepository = jpaRepository;
        this.mapper = mapper;
    }

    @Override
    public Booking save(Booking booking) {
        BookingEntity entity = mapper.toEntity(booking);
        BookingEntity saved = jpaRepository.save(entity);
        return mapper.toDomain(saved);
    }

    @Override
    public Optional<Booking> findById(UUID id) {
        return jpaRepository.findById(id).map(mapper::toDomain);
    }

    @Override
    public List<Booking> findByStoreAndTimeRange(UUID storeId, LocalDateTime startTime, LocalDateTime endTime) {
        return jpaRepository.findByStoreAndTimeRange(storeId, startTime, endTime)
                .stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }

    @Override
    public List<Booking> findByStaffAndTimeRange(UUID staffId, LocalDateTime startTime, LocalDateTime endTime) {
        return jpaRepository.findByStaffAndTimeRange(staffId, startTime, endTime)
                .stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }

    @Override
    public List<Booking> findByClientId(UUID clientId) {
        return jpaRepository.findByClientId(clientId)
                .stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }

    @Override
    public List<Booking> findByStoreAndStatus(UUID storeId, BookingStatus status) {
        return jpaRepository.findByStoreAndStatus(storeId, status)
                .stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }

    @Override
    public boolean hasOverlappingBooking(UUID staffId, LocalDateTime startTime, LocalDateTime endTime) {
        return jpaRepository.hasOverlappingBooking(staffId, startTime, endTime);
    }

    @Override
    public List<Booking> findOverlapping(UUID staffId, LocalDateTime startTime,
                                          LocalDateTime endTime, UUID excludeId) {
        return jpaRepository.findOverlapping(staffId, startTime, endTime, excludeId)
                .stream()
                .map(mapper::toDomain)
                .collect(Collectors.toList());
    }

    @Override
    public void deleteById(UUID id) {
        jpaRepository.deleteById(id);
    }

    @Override
    public long countByStoreId(UUID storeId) {
        return jpaRepository.countByStoreId(storeId);
    }
}
