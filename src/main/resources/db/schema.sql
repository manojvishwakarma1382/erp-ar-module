-- ERP Accounts Receivable schema (PostgreSQL 14+)
--
-- Run against the application database:
--   psql -h localhost -p 5432 -U erp_user -d erp_db -f src/main/resources/db/schema.sql
--
-- If the database does not exist yet, run the bootstrap section below as a superuser first.

-- ---------------------------------------------------------------------------
-- Bootstrap (run once as superuser, e.g. postgres)
-- ---------------------------------------------------------------------------
-- CREATE ROLE erp_user WITH LOGIN PASSWORD 'erp_password';
-- CREATE DATABASE erp_db OWNER erp_user;
-- GRANT ALL PRIVILEGES ON DATABASE erp_db TO erp_user;

BEGIN;

CREATE SCHEMA IF NOT EXISTS erp_db;
COMMENT ON SCHEMA erp_db IS 'Accounts Receivable module';

-- ---------------------------------------------------------------------------
-- TENANT
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.tenant (
    id          UUID            NOT NULL,
    name        VARCHAR(255)    NOT NULL,
    status      VARCHAR(50)     NOT NULL,
    created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_tenant PRIMARY KEY (id)
);

-- ---------------------------------------------------------------------------
-- CORPORATE_ENTITY
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.corporate_entity (
    id                  UUID            NOT NULL,
    tenant_id           UUID            NOT NULL,
    name                VARCHAR(255)    NOT NULL,
    base_currency       VARCHAR(3)      NOT NULL,
    parent_entity_id    UUID,

    CONSTRAINT pk_corporate_entity PRIMARY KEY (id),
    CONSTRAINT fk_corporate_entity_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id),
    CONSTRAINT fk_corporate_entity_parent
        FOREIGN KEY (parent_entity_id) REFERENCES erp_db.corporate_entity (id)
);

CREATE INDEX IF NOT EXISTS idx_corporate_entity_tenant_id
    ON erp_db.corporate_entity (tenant_id);

CREATE INDEX IF NOT EXISTS idx_corporate_entity_parent_entity_id
    ON erp_db.corporate_entity (parent_entity_id);

-- ---------------------------------------------------------------------------
-- CUSTOMER
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.customer (
    id              UUID            NOT NULL,
    tenant_id       UUID            NOT NULL,
    entity_id       UUID            NOT NULL,
    account_number  VARCHAR(50)     NOT NULL,
    legal_name      VARCHAR(255)    NOT NULL,
    tax_identifier  VARCHAR(50),

    CONSTRAINT pk_customer PRIMARY KEY (id),
    CONSTRAINT fk_customer_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id),
    CONSTRAINT fk_customer_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT uq_customer_tenant_account_number
        UNIQUE (tenant_id, account_number)
);

CREATE INDEX IF NOT EXISTS idx_customer_tenant_id
    ON erp_db.customer (tenant_id);

CREATE INDEX IF NOT EXISTS idx_customer_entity_id
    ON erp_db.customer (entity_id);

-- ---------------------------------------------------------------------------
-- INVOICE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.invoice (
    id                  UUID            NOT NULL,
    tenant_id           UUID            NOT NULL,
    entity_id           UUID            NOT NULL,
    customer_id         UUID            NOT NULL,
    invoice_number      VARCHAR(50)     NOT NULL,
    status              VARCHAR(50)     NOT NULL,
    trx_currency        VARCHAR(3)      NOT NULL,
    total_trx_amount    NUMERIC(19, 4)  NOT NULL,
    total_base_amount   NUMERIC(19, 4)  NOT NULL,
    outstanding_balance NUMERIC(19, 4)  NOT NULL,
    issue_date          TIMESTAMPTZ     NOT NULL,
    due_date            TIMESTAMPTZ     NOT NULL,

    CONSTRAINT pk_invoice PRIMARY KEY (id),
    CONSTRAINT fk_invoice_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id),
    CONSTRAINT fk_invoice_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT fk_invoice_customer
        FOREIGN KEY (customer_id) REFERENCES erp_db.customer (id),
    CONSTRAINT uq_invoice_tenant_invoice_number
        UNIQUE (tenant_id, invoice_number)
);

CREATE INDEX IF NOT EXISTS idx_invoice_tenant_id
    ON erp_db.invoice (tenant_id);

CREATE INDEX IF NOT EXISTS idx_invoice_entity_id
    ON erp_db.invoice (entity_id);

CREATE INDEX IF NOT EXISTS idx_invoice_customer_id
    ON erp_db.invoice (customer_id);

CREATE INDEX IF NOT EXISTS idx_invoice_tenant_status
    ON erp_db.invoice (tenant_id, status);

-- ---------------------------------------------------------------------------
-- INVOICE_LINE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.invoice_line (
    id              UUID            NOT NULL,
    invoice_id      UUID            NOT NULL,
    line_number     INTEGER         NOT NULL,
    description     VARCHAR(500)    NOT NULL,
    quantity        NUMERIC(19, 4)  NOT NULL,
    unit_price      NUMERIC(19, 4)  NOT NULL,

    CONSTRAINT pk_invoice_line PRIMARY KEY (id),
    CONSTRAINT fk_invoice_line_invoice
        FOREIGN KEY (invoice_id) REFERENCES erp_db.invoice (id),
    CONSTRAINT uq_invoice_line_invoice_line_number
        UNIQUE (invoice_id, line_number),
    CONSTRAINT chk_invoice_line_quantity_positive
        CHECK (quantity > 0)
);

CREATE INDEX IF NOT EXISTS idx_invoice_line_invoice_id
    ON erp_db.invoice_line (invoice_id);

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------
GRANT USAGE ON SCHEMA erp_db TO erp_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA erp_db TO erp_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA erp_db
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO erp_user;

COMMIT;
