CREATE TABLE IF NOT EXISTS daily_booking_stats (
    id          BIGSERIAL PRIMARY KEY,
    store_id    UUID NOT NULL,
    stat_date   DATE NOT NULL,
    total_bookings INT NOT NULL DEFAULT 0,
    pending_count  INT NOT NULL DEFAULT 0,
    confirmed_count INT NOT NULL DEFAULT 0,
    completed_count INT NOT NULL DEFAULT 0,
    cancelled_count INT NOT NULL DEFAULT 0,
    no_show_count   INT NOT NULL DEFAULT 0,
    UNIQUE(store_id, stat_date)
);

CREATE TABLE IF NOT EXISTS daily_revenue_stats (
    id          BIGSERIAL PRIMARY KEY,
    store_id    UUID NOT NULL,
    stat_date   DATE NOT NULL,
    total_revenue DECIMAL(12,2) NOT NULL DEFAULT 0,
    booking_count INT NOT NULL DEFAULT 0,
    UNIQUE(store_id, stat_date)
);

CREATE INDEX idx_stats_store_date ON daily_booking_stats(store_id, stat_date);
CREATE INDEX idx_revenue_store_date ON daily_revenue_stats(store_id, stat_date);
