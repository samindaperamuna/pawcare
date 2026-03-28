CREATE TABLE appointments (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pet_id       UUID NOT NULL REFERENCES pets(id),
    vet_id       UUID NOT NULL REFERENCES vets(id),
    owner_id     UUID NOT NULL REFERENCES users(id),
    scheduled_at TIMESTAMPTZ NOT NULL,
    reason       TEXT,
    status       VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    notes        TEXT,
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by   UUID, updated_by UUID,
    deleted_at   TIMESTAMPTZ, deleted_by UUID
);

CREATE INDEX idx_appt_owner    ON appointments(owner_id)     WHERE deleted_at IS NULL;
CREATE INDEX idx_appt_vet_time ON appointments(vet_id, scheduled_at) WHERE deleted_at IS NULL;

CREATE TABLE appointments_aud (
    id UUID, rev INTEGER NOT NULL, revtype SMALLINT,
    pet_id UUID, vet_id UUID, owner_id UUID,
    scheduled_at TIMESTAMPTZ, reason TEXT, status VARCHAR(20), notes TEXT,
    PRIMARY KEY (id, rev)
);
