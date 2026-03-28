-- Hibernate Envers revision info table
CREATE TABLE revinfo (
    rev        SERIAL PRIMARY KEY,
    revtstmp  BIGINT NOT NULL,
    changed_by UUID
);

-- Sequence for revinfo table
CREATE SEQUENCE revinfo_seq 
    START WITH 1 
    INCREMENT BY 50; -- Hibernate's default 'pooled' increment is 50
