package com.randev.booking.api.graphql;

import com.randev.booking.application.port.in.*;
import com.randev.booking.application.port.in.CreateBookingUseCase.CreateBookingCommand;
import com.randev.booking.application.port.in.CancelBookingUseCase.CancelBookingCommand;
import com.randev.booking.application.port.in.RescheduleBookingUseCase.RescheduleBookingCommand;
import com.randev.booking.application.port.in.CompleteBookingUseCase.CompleteBookingCommand;
import com.randev.booking.application.port.in.WalkInBookingUseCase.WalkInBookingCommand;
import com.randev.booking.application.port.in.GetAvailabilityUseCase.GetAvailabilityCommand;
import com.randev.booking.domain.model.Booking;
import com.randev.booking.domain.model.BookingStatus;
import com.randev.booking.domain.model.TimeSlot;

import org.springframework.graphql.data.method.annotation.Argument;
import org.springframework.graphql.data.method.annotation.MutationMapping;
import org.springframework.graphql.data.method.annotation.QueryMapping;
import org.springframework.graphql.data.method.annotation.SubscriptionMapping;
import org.springframework.stereotype.Controller;

import reactor.core.publisher.Flux;
import reactor.core.publisher.Sinks;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

/**
 * GraphQL controller exposing booking operations.
 * Delegates to use cases following Clean Architecture.
 *
 * @author Randev Platform Team
 * @since 1.0.0
 */
@Controller
public class BookingGraphQLController {

    private final CreateBookingUseCase createBookingUseCase;
    private final CancelBookingUseCase cancelBookingUseCase;
    private final RescheduleBookingUseCase rescheduleBookingUseCase;
    private final CompleteBookingUseCase completeBookingUseCase;
    private final GetAvailabilityUseCase getAvailabilityUseCase;
    private final GetBookingsByStoreUseCase getBookingsByStoreUseCase;
    private final GetBookingsByStaffUseCase getBookingsByStaffUseCase;
    private final GetBookingsByClientUseCase getBookingsByClientUseCase;
    private final WalkInBookingUseCase walkInBookingUseCase;
    private final Sinks.Many<Booking> bookingSink = Sinks.many().multicast().onBackpressureBuffer();

    public BookingGraphQLController(CreateBookingUseCase createBookingUseCase,
                                     CancelBookingUseCase cancelBookingUseCase,
                                     RescheduleBookingUseCase rescheduleBookingUseCase,
                                     CompleteBookingUseCase completeBookingUseCase,
                                     GetAvailabilityUseCase getAvailabilityUseCase,
                                     GetBookingsByStoreUseCase getBookingsByStoreUseCase,
                                     GetBookingsByStaffUseCase getBookingsByStaffUseCase,
                                     GetBookingsByClientUseCase getBookingsByClientUseCase,
                                     WalkInBookingUseCase walkInBookingUseCase) {
        this.createBookingUseCase = createBookingUseCase;
        this.cancelBookingUseCase = cancelBookingUseCase;
        this.rescheduleBookingUseCase = rescheduleBookingUseCase;
        this.completeBookingUseCase = completeBookingUseCase;
        this.getAvailabilityUseCase = getAvailabilityUseCase;
        this.getBookingsByStoreUseCase = getBookingsByStoreUseCase;
        this.getBookingsByStaffUseCase = getBookingsByStaffUseCase;
        this.getBookingsByClientUseCase = getBookingsByClientUseCase;
        this.walkInBookingUseCase = walkInBookingUseCase;
    }

    /** Query: Get a single booking by ID. */
    @QueryMapping
    public Booking booking(@Argument UUID id) {
        // Implementation would use a GetBookingByIdUseCase
        return null;
    }

    /** Query: Get availability for a store/service/date range. */
    @QueryMapping
    public List<TimeSlot> availability(@Argument UUID storeId,
                                        @Argument UUID staffId,
                                        @Argument UUID serviceId,
                                        @Argument LocalDate dateFrom,
                                        @Argument LocalDate dateTo,
                                        @Argument UUID tenantId) {
        return getAvailabilityUseCase.getAvailability(
                new GetAvailabilityCommand(storeId, staffId, serviceId, dateFrom, dateTo, tenantId));
    }

    /** Query: Get bookings for a store calendar. */
    @QueryMapping
    public List<Booking> storeCalendar(@Argument UUID storeId,
                                        @Argument LocalDate date) {
        return getBookingsByStoreUseCase.getByStoreAndDate(storeId, date);
    }

    /** Query: Get staff calendar. */
    @QueryMapping
    public List<Booking> staffCalendar(@Argument UUID staffId,
                                        @Argument LocalDate date) {
        return getBookingsByStaffUseCase.getByStaffAndDate(staffId, date);
    }

    /** Query: Get my bookings as a client. */
    @QueryMapping
    public List<Booking> myBookings(@Argument UUID clientId) {
        return getBookingsByClientUseCase.getByClient(clientId);
    }

    /** Query: Get bookings by status for a store. */
    @QueryMapping
    public List<Booking> bookings(@Argument UUID storeId,
                                   @Argument BookingStatus status) {
        return null; // Would delegate to a specific use case
    }

    /** Mutation: Create a new booking. */
    @MutationMapping
    public Booking createBooking(@Argument UUID clientId,
                                  @Argument UUID storeId,
                                  @Argument UUID staffId,
                                  @Argument UUID serviceId,
                                  @Argument LocalDateTime startTime,
                                  @Argument LocalDateTime endTime,
                                  @Argument String source,
                                  @Argument String clientNotes,
                                  @Argument UUID tenantId) {
        var command = new CreateBookingCommand(
                clientId, storeId, staffId, serviceId, startTime, endTime,
                com.randev.booking.domain.model.BookingSource.valueOf(source),
                clientNotes, tenantId);
        Booking booking = createBookingUseCase.create(command);
        bookingSink.tryEmitNext(booking);
        return booking;
    }

    /** Mutation: Cancel a booking. */
    @MutationMapping
    public Booking cancelBooking(@Argument UUID bookingId,
                                  @Argument UUID cancelledByUserId,
                                  @Argument String reason,
                                  @Argument long cancellationWindowMinutes) {
        var command = new CancelBookingCommand(bookingId, cancelledByUserId,
                reason, cancellationWindowMinutes);
        Booking booking = cancelBookingUseCase.cancel(command);
        bookingSink.tryEmitNext(booking);
        return booking;
    }

    /** Mutation: Reschedule a booking. */
    @MutationMapping
    public Booking rescheduleBooking(@Argument UUID bookingId,
                                      @Argument UUID requestedByUserId,
                                      @Argument LocalDateTime newStartTime,
                                      @Argument LocalDateTime newEndTime) {
        var command = new RescheduleBookingCommand(bookingId, requestedByUserId,
                newStartTime, newEndTime);
        Booking booking = rescheduleBookingUseCase.reschedule(command);
        bookingSink.tryEmitNext(booking);
        return booking;
    }

    /** Mutation: Complete a booking. */
    @MutationMapping
    public Booking completeBooking(@Argument UUID bookingId,
                                    @Argument UUID completedByStaffId,
                                    @Argument String completionNotes) {
        var command = new CompleteBookingCommand(bookingId, completedByStaffId, completionNotes);
        Booking booking = completeBookingUseCase.complete(command);
        bookingSink.tryEmitNext(booking);
        return booking;
    }

    /** Mutation: Create a walk-in booking. */
    @MutationMapping
    public Booking walkInBooking(@Argument String clientName,
                                  @Argument String clientPhone,
                                  @Argument String clientEmail,
                                  @Argument UUID storeId,
                                  @Argument UUID staffId,
                                  @Argument UUID serviceId,
                                  @Argument LocalDateTime startTime,
                                  @Argument LocalDateTime endTime,
                                  @Argument UUID tenantId) {
        var command = new WalkInBookingCommand(
                clientName, clientPhone, clientEmail, storeId, staffId,
                serviceId, startTime, endTime, tenantId);
        Booking booking = walkInBookingUseCase.createWalkIn(command);
        bookingSink.tryEmitNext(booking);
        return booking;
    }

    /** Subscription: Real-time booking updates. */
    @SubscriptionMapping
    public Flux<Booking> bookingUpdated() {
        return bookingSink.asFlux();
    }
}
