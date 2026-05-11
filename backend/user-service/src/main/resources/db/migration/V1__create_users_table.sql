CREATE TABLE IF NOT EXISTS users (
    id          UUID PRIMARY KEY,
    email       VARCHAR(255) NOT NULL UNIQUE,
    phone       VARCHAR(50),
    first_name  VARCHAR(255),
    last_name   VARCHAR(255),
    avatar      VARCHAR(500),
    role        VARCHAR(20) NOT NULL DEFAULT 'CLIENT',
    status      VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS client_profiles (
    user_id             UUID PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
    preferences         TEXT,
    favorite_store_ids  TEXT,
    created_at          TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at          TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_user_email ON users(email);
CREATE INDEX idx_user_role ON users(role);

ALTER TABLE users ADD CONSTRAINT chk_user_role
    CHECK (role IN ('SUPER_ADMIN', 'BUSINESS_MANAGER', 'STORE_MANAGER', 'STAFF', 'CLIENT'));
ALTER TABLE users ADD CONSTRAINT chk_user_status
    CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'));
