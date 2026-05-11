CREATE TABLE IF NOT EXISTS conversations (
    id          UUID PRIMARY KEY,
    user_id     UUID NOT NULL,
    channel     VARCHAR(50) NOT NULL,
    status      VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    created_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS conversation_messages (
    id              UUID PRIMARY KEY,
    conversation_id UUID NOT NULL REFERENCES conversations(id) ON DELETE CASCADE,
    role            VARCHAR(20) NOT NULL,
    content         TEXT,
    intent          VARCHAR(30),
    timestamp       TIMESTAMP WITH TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_conv_user ON conversations(user_id);
CREATE INDEX idx_msg_conv ON conversation_messages(conversation_id);

ALTER TABLE conversations ADD CONSTRAINT chk_conv_status
    CHECK (status IN ('ACTIVE', 'CLOSED', 'ESCALATED'));
ALTER TABLE conversation_messages ADD CONSTRAINT chk_msg_role
    CHECK (role IN ('USER', 'BOT', 'SYSTEM'));
