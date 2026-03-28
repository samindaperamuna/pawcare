CREATE TABLE notification_log (
    id                UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    event_id          UUID        NOT NULL,
    recipient_id      UUID        NOT NULL,
    recipient_address TEXT        NOT NULL,
    channel           VARCHAR(10) NOT NULL,
    event_type        VARCHAR(50) NOT NULL,
    status            VARCHAR(10) NOT NULL,
    error_message     TEXT,
    sent_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX idx_notif_recipient ON notification_log(recipient_id);
CREATE INDEX idx_notif_event     ON notification_log(event_id);
