package com.randev.booking.application.service;

import com.randev.booking.application.port.in.GetAvailabilityUseCase;
import com.randev.booking.domain.model.TimeSlot;
import com.randev.booking.domain.repository.BookingRepository;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;

/**
 * Service implementation for the {@link GetAvailabilityUseCase}.
 * Computes available slots by subtracting existing bookings from working hours.
 *
 * <p>Simplified implementation — in production this queries business-service
 * for working hours, breaks, and holidays, then subtracts existing bookings.</p>
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Service
@Transactional(readOnly = true)
public class GetAvailabilityService implements GetAvailabilityUseCase {

    private final BookingRepository bookingRepository;

    public GetAvailabilityService(BookingRepository bookingRepository) {
        this.bookingRepository = bookingRepository;
    }

    @Override
    public List<TimeSlot> getAvailability(GetAvailabilityCommand command) {
        LocalDateTime rangeStart = command.dateFrom().atStartOfDay();
        LocalDateTime rangeEnd = command.dateTo().atTime(LocalTime.MAX);

        // Get existing bookings for the staff/store in the range
        List<TimeSlot> bookedSlots = bookingRepository
                .findByStaffAndTimeRange(command.staffId(), rangeStart, rangeEnd)
                .stream()
                .filter(b -> b.getStatus() == com.randev.booking.domain.model.BookingStatus.CONFIRMED
                        || b.getStatus() == com.randev.booking.domain.model.BookingStatus.PENDING)
                .map(b -> TimeSlot.of(b.getStartTime(), b.getEndTime(), false))
                .sorted(Comparator.comparing(TimeSlot::start))
                .toList();

        // Generate candidate slots (9 AM to 5 PM in 30-min increments as placeholder)
        // In production, this would come from business-service working hours
        List<TimeSlot> availableSlots = new ArrayList<>();
        LocalDateTime current = rangeStart;

        while (!current.isAfter(rangeEnd)) {
            LocalTime time = current.toLocalTime();
            if (!time.isBefore(LocalTime.of(9, 0)) && time.isBefore(LocalTime.of(17, 0))) {
                LocalDateTime slotEnd = current.plusMinutes(30);
                boolean isAvailable = bookedSlots.stream()
                        .noneMatch(b -> b.overlaps(current, slotEnd));
                if (isAvailable) {
                    availableSlots.add(TimeSlot.of(current, slotEnd, true));
                }
            }
            current = current.plusMinutes(30);
        }

        return availableSlots;
    }
}
