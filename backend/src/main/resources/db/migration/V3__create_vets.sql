CREATE TABLE vets (
    id               UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name        VARCHAR(100) NOT NULL,
    specialty        VARCHAR(200),
    experience_years INT          NOT NULL DEFAULT 0,
    rating           NUMERIC(3,1),
    availability     VARCHAR(20)  NOT NULL DEFAULT 'AVAILABLE',
    photo_emoji      VARCHAR(10),
    bio              TEXT,
    created_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at       TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by       UUID, updated_by UUID,
    deleted_at       TIMESTAMPTZ, deleted_by UUID
);

CREATE TABLE vet_schedules (
    id                    UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    vet_id                UUID NOT NULL REFERENCES vets(id) ON DELETE CASCADE,
    day_of_week           VARCHAR(10) NOT NULL,
    start_time            TIME NOT NULL,
    end_time              TIME NOT NULL,
    slot_duration_minutes INT  NOT NULL DEFAULT 30,
    created_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at            TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by            UUID, updated_by UUID,
    deleted_at            TIMESTAMPTZ, deleted_by UUID
);
