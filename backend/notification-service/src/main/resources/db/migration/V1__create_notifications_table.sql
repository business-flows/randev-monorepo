CREATE TABLE IF NOT EXISTS notifications (
    id            UUID PRIMARY KEY,
    recipient_id  UUID NOT NULL,
    booking_id    UUID,
    channel       VARCHAR(20) NOT NULL,
    type          VARCHAR(30) NOT NULL,
    subject       VARCHAR(500),
    content       TEXT,
    status        VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    created_at    TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    sent_at       TIMESTAMP WITH TIME ZONE
);

CREATE INDEX idx_notif_recipient ON notifications(recipient_id);
CREATE INDEX idx_notif_status ON notifications(status);
CREATE INDEX idx_notif_booking ON notifications(booking_id);

ALTER TABLE notifications ADD CONSTRAINT chk_notif_channel
    CHECK (channel IN ('SMS', 'EMAIL', 'PUSH'));
ALTER TABLE notifications ADD CONSTRAINT chk_notif_status
    CHECK (status IN ('PENDING', 'SENT', 'FAILED'));
