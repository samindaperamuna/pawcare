CREATE TABLE vaccine_records (
    id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pet_id       UUID NOT NULL REFERENCES pets(id),
    vaccine_name VARCHAR(100) NOT NULL,
    given_date   DATE,
    due_date     DATE,
    status       VARCHAR(20) NOT NULL DEFAULT 'UPCOMING',
    created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by   UUID, updated_by UUID,
    deleted_at   TIMESTAMPTZ, deleted_by UUID
);
CREATE INDEX idx_vaccine_pet ON vaccine_records(pet_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_vaccine_due ON vaccine_records(due_date) WHERE status = 'UPCOMING';

CREATE TABLE vaccine_records_aud (
    id UUID, rev INTEGER NOT NULL, revtype SMALLINT,
    pet_id UUID, vaccine_name VARCHAR(100), given_date DATE, due_date DATE, status VARCHAR(20),
    PRIMARY KEY (id, rev)
);

CREATE TABLE medical_records (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pet_id         UUID NOT NULL REFERENCES pets(id),
    vet_id         UUID NOT NULL REFERENCES vets(id),
    appointment_id UUID REFERENCES appointments(id),
    diagnosis      TEXT,
    treatment      TEXT,
    notes          TEXT,
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by     UUID, updated_by UUID,
    deleted_at     TIMESTAMPTZ, deleted_by UUID
);
CREATE INDEX idx_medical_pet ON medical_records(pet_id) WHERE deleted_at IS NULL;

CREATE TABLE medical_records_aud (
    id UUID, rev INTEGER NOT NULL, revtype SMALLINT,
    pet_id UUID, vet_id UUID, appointment_id UUID,
    diagnosis TEXT, treatment TEXT, notes TEXT,
    PRIMARY KEY (id, rev)
);
