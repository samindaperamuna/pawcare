CREATE TABLE pets (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    owner_id    UUID NOT NULL REFERENCES users(id),
    name        VARCHAR(100) NOT NULL,
    species     VARCHAR(20)  NOT NULL,
    breed       VARCHAR(100),
    gender      VARCHAR(10),
    dob         DATE,
    weight_kg   NUMERIC(5,2),
    neutered    BOOLEAN NOT NULL DEFAULT FALSE,
    microchip   VARCHAR(50) UNIQUE,
    insurance   VARCHAR(100),
    blood_type  VARCHAR(20),
    emoji       VARCHAR(10),
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by  UUID, updated_by UUID,
    deleted_at  TIMESTAMPTZ, deleted_by UUID
);

CREATE INDEX idx_pets_owner ON pets(owner_id) WHERE deleted_at IS NULL;

-- Envers audit table
CREATE TABLE pets_aud (
    id UUID, rev INTEGER NOT NULL, revtype SMALLINT,
    owner_id UUID, name VARCHAR(100), species VARCHAR(20),
    breed VARCHAR(100), gender VARCHAR(10), dob DATE,
    weight_kg NUMERIC(5,2), neutered BOOLEAN, microchip VARCHAR(50),
    insurance VARCHAR(100), blood_type VARCHAR(20), emoji VARCHAR(10),
    PRIMARY KEY (id, rev)
);

CREATE TABLE weight_history (
    id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pet_id      UUID NOT NULL REFERENCES pets(id),
    weight_kg   NUMERIC(5,2) NOT NULL,
    recorded_at DATE NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
    created_by  UUID, updated_by UUID,
    deleted_at  TIMESTAMPTZ, deleted_by UUID
);
