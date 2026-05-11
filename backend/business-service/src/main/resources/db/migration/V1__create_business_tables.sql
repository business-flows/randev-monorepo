-- V1: Create business, store, staff, and service tables

CREATE TABLE IF NOT EXISTS businesses (
    id          UUID PRIMARY KEY,
    name        VARCHAR(255) NOT NULL,
    slug        VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    logo        VARCHAR(500),
    status      VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS stores (
    id          UUID PRIMARY KEY,
    business_id UUID NOT NULL REFERENCES businesses(id) ON DELETE CASCADE,
    name        VARCHAR(255) NOT NULL,
    address     TEXT,
    phone       VARCHAR(50),
    email       VARCHAR(255),
    timezone    VARCHAR(50) NOT NULL DEFAULT 'UTC',
    settings    TEXT,
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS staff (
    id          UUID PRIMARY KEY,
    store_id    UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    name        VARCHAR(255) NOT NULL,
    email       VARCHAR(255),
    phone       VARCHAR(50),
    role        VARCHAR(20) NOT NULL DEFAULT 'STAFF',
    avatar      VARCHAR(500),
    bio         TEXT,
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS services (
    id              UUID PRIMARY KEY,
    store_id        UUID NOT NULL REFERENCES stores(id) ON DELETE CASCADE,
    name            VARCHAR(255) NOT NULL,
    description     TEXT,
    duration_minutes INT NOT NULL,
    price           DECIMAL(10,2),
    buffer_minutes  INT DEFAULT 0,
    category        VARCHAR(20),
    created_at      TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at      TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_store_business ON stores(business_id);
CREATE INDEX idx_staff_store ON staff(store_id);
CREATE INDEX idx_service_store ON services(store_id);
CREATE INDEX idx_business_status ON businesses(status);

ALTER TABLE businesses ADD CONSTRAINT chk_business_status
    CHECK (status IN ('PENDING', 'ACTIVE', 'SUSPENDED'));

ALTER TABLE staff ADD CONSTRAINT chk_staff_role
    CHECK (role IN ('STORE_MANAGER', 'STAFF'));
