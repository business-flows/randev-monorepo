-- V1: Create bookings table
CREATE TABLE IF NOT EXISTS bookings (
    id              UUID PRIMARY KEY,
    client_id       UUID NOT NULL,
    store_id        UUID NOT NULL,
    staff_id        UUID,
    service_id      UUID NOT NULL,
    start_time      TIMESTAMP NOT NULL,
    end_time        TIMESTAMP NOT NULL,
    status          VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    source          VARCHAR(20) NOT NULL DEFAULT 'APP',
    client_notes    TEXT,
    staff_notes     TEXT,
    created_at      TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    tenant_id       UUID
);

CREATE INDEX idx_booking_store_time ON bookings (store_id, start_time, end_time);
CREATE INDEX idx_booking_staff_time ON bookings (staff_id, start_time, end_time);
CREATE INDEX idx_booking_client ON bookings (client_id);
CREATE INDEX idx_booking_status ON bookings (status);
CREATE INDEX idx_booking_tenant ON bookings (tenant_id);

-- Add check constraint for status values
ALTER TABLE bookings
    ADD CONSTRAINT chk_booking_status
    CHECK (status IN ('PENDING', 'CONFIRMED', 'COMPLETED', 'CANCELLED', 'NO_SHOW'));

ALTER TABLE bookings
    ADD CONSTRAINT chk_booking_source
    CHECK (source IN ('APP', 'WEB', 'WALK_IN', 'WHATSAPP', 'MESSENGER', 'TELEGRAM', 'AI_BOT'));

-- Add check for valid time range
ALTER TABLE bookings
    ADD CONSTRAINT chk_booking_time_range
    CHECK (end_time > start_time);
