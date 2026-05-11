package com.randev.booking.integration;

import com.randev.booking.BookingServiceApplication;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingSource;
import com.randev.booking.domain.model.BookingStatus;
import com.randev.booking.domain.repository.BookingRepository;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;

import java.time.LocalDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.*;

/**
 * Integration tests for the Booking Service with Testcontainers.
 * Verifies database operations and repository layer.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@SpringBootTest(classes = BookingServiceApplication.class)
@Testcontainers
class BookingServiceIntegrationTest {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>("postgres:17-alpine")
            .withDatabaseName("booking_db")
            .withUsername("randev")
            .withPassword("randev123");

    @DynamicPropertySource
    static void configureProperties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", postgres::getUsername);
        registry.add("spring.datasource.password", postgres::getPassword);
        registry.add("spring.flyway.enabled", () -> "true");
    }

    @Autowired
    private BookingRepository bookingRepository;

    @Test
    void shouldSaveAndRetrieveBooking() {
        UUID clientId = UUID.randomUUID();
        UUID storeId = UUID.randomUUID();
        UUID staffId = UUID.randomUUID();
        UUID serviceId = UUID.randomUUID();
        UUID tenantId = UUID.randomUUID();
        LocalDateTime start = LocalDateTime.now().plusDays(1).withNano(0);
        LocalDateTime end = start.plusMinutes(30);

        Booking booking = Booking.create(clientId, storeId, staffId, serviceId,
                start, end, BookingSource.APP, tenantId);

        Booking saved = bookingRepository.save(booking);
        Booking retrieved = bookingRepository.findById(saved.getId()).orElseThrow();

        assertThat(retrieved.getId()).isEqualTo(saved.getId());
        assertThat(retrieved.getClientId()).isEqualTo(clientId);
        assertThat(retrieved.getStatus()).isEqualTo(BookingStatus.PENDING);
        assertThat(retrieved.getStoreId()).isEqualTo(storeId);
    }

    @Test
    void shouldFindByStoreAndDateRange() {
        UUID storeId = UUID.randomUUID();
        UUID tenantId = UUID.randomUUID();
        LocalDateTime start = LocalDateTime.now().plusDays(1).withHour(10).withMinute(0).withSecond(0).withNano(0);

        Booking booking1 = Booking.create(UUID.randomUUID(), storeId, UUID.randomUUID(),
                UUID.randomUUID(), start, start.plusMinutes(30), BookingSource.APP, tenantId);
        Booking booking2 = Booking.create(UUID.randomUUID(), storeId, UUID.randomUUID(),
                UUID.randomUUID(), start.plusHours(1), start.plusHours(1).plusMinutes(30),
                BookingSource.WEB, tenantId);

        bookingRepository.save(booking1);
        bookingRepository.save(booking2);

        var results = bookingRepository.findByStoreAndTimeRange(
                storeId, start.minusHours(1), start.plusHours(3));

        assertThat(results).hasSizeGreaterThanOrEqualTo(2);
    }

    @Test
    void shouldDetectOverlappingBooking() {
        UUID staffId = UUID.randomUUID();
        UUID storeId = UUID.randomUUID();
        UUID tenantId = UUID.randomUUID();
        LocalDateTime start = LocalDateTime.now().plusDays(1).withHour(10).withMinute(0).withSecond(0).withNano(0);

        Booking booking = Booking.create(UUID.randomUUID(), storeId, staffId,
                UUID.randomUUID(), start, start.plusMinutes(30), BookingSource.APP, tenantId);
        bookingRepository.save(booking);

        boolean overlaps = bookingRepository.hasOverlappingBooking(staffId, start.plusMinutes(10), start.plusMinutes(40));

        assertThat(overlaps).isTrue();
    }

    @Test
    void shouldDeleteBooking() {
        UUID tenantId = UUID.randomUUID();
        LocalDateTime start = LocalDateTime.now().plusDays(1).withNano(0);
        Booking booking = Booking.create(UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(),
                UUID.randomUUID(), start, start.plusMinutes(30), BookingSource.APP, tenantId);
        Booking saved = bookingRepository.save(booking);

        bookingRepository.deleteById(saved.getId());

        assertThat(bookingRepository.findById(saved.getId())).isEmpty();
    }
}
