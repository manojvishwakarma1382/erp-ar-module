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
-- TAX_CONFIGURATION
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.tax_configuration (
    id              UUID            NOT NULL,
    tax_code        VARCHAR(50)     NOT NULL,
    rate_percentage NUMERIC(19, 4)  NOT NULL,

    CONSTRAINT pk_tax_configuration PRIMARY KEY (id),
    CONSTRAINT uq_tax_configuration_tax_code UNIQUE (tax_code),
    CONSTRAINT chk_tax_configuration_rate_percentage_non_negative
        CHECK (rate_percentage >= 0)
);

-- ---------------------------------------------------------------------------
-- GL_ACCOUNT
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.gl_account (
    id              UUID            NOT NULL,
    entity_id       UUID            NOT NULL,
    account_number  VARCHAR(50)     NOT NULL,
    name            VARCHAR(255)    NOT NULL,
    account_type    VARCHAR(50)     NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,

    CONSTRAINT pk_gl_account PRIMARY KEY (id),
    CONSTRAINT fk_gl_account_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT uq_gl_account_entity_account_number
        UNIQUE (entity_id, account_number)
);

CREATE INDEX IF NOT EXISTS idx_gl_account_entity_id
    ON erp_db.gl_account (entity_id);

-- ---------------------------------------------------------------------------
-- GL_PERIOD
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.gl_period (
    id              UUID            NOT NULL,
    entity_id       UUID            NOT NULL,
    fiscal_year     INTEGER         NOT NULL,
    fiscal_period   INTEGER         NOT NULL,
    start_date      DATE            NOT NULL,
    end_date        DATE            NOT NULL,
    status          VARCHAR(50)     NOT NULL,

    CONSTRAINT pk_gl_period PRIMARY KEY (id),
    CONSTRAINT fk_gl_period_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT uq_gl_period_entity_year_period
        UNIQUE (entity_id, fiscal_year, fiscal_period),
    CONSTRAINT chk_gl_period_fiscal_period_range
        CHECK (fiscal_period >= 1 AND fiscal_period <= 12),
    CONSTRAINT chk_gl_period_date_range
        CHECK (end_date >= start_date)
);

CREATE INDEX IF NOT EXISTS idx_gl_period_entity_id
    ON erp_db.gl_period (entity_id);

-- ---------------------------------------------------------------------------
-- EXCHANGE_RATE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.exchange_rate (
    id              UUID            NOT NULL,
    entity_id       UUID            NOT NULL,
    from_currency   VARCHAR(3)      NOT NULL,
    to_currency     VARCHAR(3)      NOT NULL,
    rate            NUMERIC(19, 8)  NOT NULL,
    effective_start TIMESTAMPTZ     NOT NULL,
    effective_end   TIMESTAMPTZ,

    CONSTRAINT pk_exchange_rate PRIMARY KEY (id),
    CONSTRAINT fk_exchange_rate_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT chk_exchange_rate_rate_positive
        CHECK (rate > 0),
    CONSTRAINT chk_exchange_rate_effective_range
        CHECK (effective_end IS NULL OR effective_end >= effective_start)
);

CREATE INDEX IF NOT EXISTS idx_exchange_rate_entity_id
    ON erp_db.exchange_rate (entity_id);

CREATE INDEX IF NOT EXISTS idx_exchange_rate_entity_currencies
    ON erp_db.exchange_rate (entity_id, from_currency, to_currency, effective_start);

-- ---------------------------------------------------------------------------
-- PAYMENT
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.payment (
    id                  UUID            NOT NULL,
    tenant_id           UUID            NOT NULL,
    entity_id           UUID            NOT NULL,
    customer_id         UUID            NOT NULL,
    payment_ref         VARCHAR(100)    NOT NULL,
    payment_method      VARCHAR(50)     NOT NULL,
    currency            VARCHAR(3)      NOT NULL,
    amount_trx          NUMERIC(19, 4)  NOT NULL,
    amount_base         NUMERIC(19, 4)  NOT NULL,
    unallocated_amount  NUMERIC(19, 4)  NOT NULL,
    payment_date        TIMESTAMPTZ     NOT NULL,

    CONSTRAINT pk_payment PRIMARY KEY (id),
    CONSTRAINT fk_payment_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id),
    CONSTRAINT fk_payment_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT fk_payment_customer
        FOREIGN KEY (customer_id) REFERENCES erp_db.customer (id),
    CONSTRAINT uq_payment_tenant_payment_ref
        UNIQUE (tenant_id, payment_ref)
);

CREATE INDEX IF NOT EXISTS idx_payment_tenant_id
    ON erp_db.payment (tenant_id);

CREATE INDEX IF NOT EXISTS idx_payment_entity_id
    ON erp_db.payment (entity_id);

CREATE INDEX IF NOT EXISTS idx_payment_customer_id
    ON erp_db.payment (customer_id);

-- ---------------------------------------------------------------------------
-- PAYMENT_ALLOCATION
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.payment_allocation (
    id                      UUID            NOT NULL,
    payment_id              UUID            NOT NULL,
    invoice_id              UUID            NOT NULL,
    allocated_amount_trx    NUMERIC(19, 4)  NOT NULL,
    allocated_amount_base   NUMERIC(19, 4)  NOT NULL,
    allocated_at            TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_payment_allocation PRIMARY KEY (id),
    CONSTRAINT fk_payment_allocation_payment
        FOREIGN KEY (payment_id) REFERENCES erp_db.payment (id),
    CONSTRAINT fk_payment_allocation_invoice
        FOREIGN KEY (invoice_id) REFERENCES erp_db.invoice (id),
    CONSTRAINT chk_payment_allocation_amounts_non_negative
        CHECK (allocated_amount_trx >= 0 AND allocated_amount_base >= 0)
);

CREATE INDEX IF NOT EXISTS idx_payment_allocation_payment_id
    ON erp_db.payment_allocation (payment_id);

CREATE INDEX IF NOT EXISTS idx_payment_allocation_invoice_id
    ON erp_db.payment_allocation (invoice_id);

-- ---------------------------------------------------------------------------
-- CREDIT_MEMO
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.credit_memo (
    id                      UUID            NOT NULL,
    tenant_id               UUID            NOT NULL,
    entity_id               UUID            NOT NULL,
    customer_id             UUID            NOT NULL,
    memo_number             VARCHAR(50)     NOT NULL,
    status                  VARCHAR(50)     NOT NULL,
    total_amount_trx        NUMERIC(19, 4)  NOT NULL,
    remaining_amount_trx    NUMERIC(19, 4)  NOT NULL,
    issue_date              TIMESTAMPTZ     NOT NULL,

    CONSTRAINT pk_credit_memo PRIMARY KEY (id),
    CONSTRAINT fk_credit_memo_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id),
    CONSTRAINT fk_credit_memo_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT fk_credit_memo_customer
        FOREIGN KEY (customer_id) REFERENCES erp_db.customer (id),
    CONSTRAINT uq_credit_memo_tenant_memo_number
        UNIQUE (tenant_id, memo_number)
);

CREATE INDEX IF NOT EXISTS idx_credit_memo_tenant_id
    ON erp_db.credit_memo (tenant_id);

CREATE INDEX IF NOT EXISTS idx_credit_memo_entity_id
    ON erp_db.credit_memo (entity_id);

CREATE INDEX IF NOT EXISTS idx_credit_memo_customer_id
    ON erp_db.credit_memo (customer_id);

-- ---------------------------------------------------------------------------
-- CREDIT_MEMO_ALLOCATION
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.credit_memo_allocation (
    id                  UUID            NOT NULL,
    credit_memo_id      UUID            NOT NULL,
    invoice_id          UUID            NOT NULL,
    applied_amount_trx  NUMERIC(19, 4)  NOT NULL,
    applied_at          TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_credit_memo_allocation PRIMARY KEY (id),
    CONSTRAINT fk_credit_memo_allocation_credit_memo
        FOREIGN KEY (credit_memo_id) REFERENCES erp_db.credit_memo (id),
    CONSTRAINT fk_credit_memo_allocation_invoice
        FOREIGN KEY (invoice_id) REFERENCES erp_db.invoice (id),
    CONSTRAINT chk_credit_memo_allocation_amount_non_negative
        CHECK (applied_amount_trx >= 0)
);

CREATE INDEX IF NOT EXISTS idx_credit_memo_allocation_credit_memo_id
    ON erp_db.credit_memo_allocation (credit_memo_id);

CREATE INDEX IF NOT EXISTS idx_credit_memo_allocation_invoice_id
    ON erp_db.credit_memo_allocation (invoice_id);

-- ---------------------------------------------------------------------------
-- JOURNAL_ENTRY
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.journal_entry (
    id                      UUID            NOT NULL,
    tenant_id               UUID            NOT NULL,
    entity_id               UUID            NOT NULL,
    gl_period_id            UUID            NOT NULL,
    entry_number            VARCHAR(50)     NOT NULL,
    source_document_type    VARCHAR(50)     NOT NULL,
    source_document_id      UUID            NOT NULL,
    posting_date            TIMESTAMPTZ     NOT NULL,
    description             VARCHAR(500)    NOT NULL,

    CONSTRAINT pk_journal_entry PRIMARY KEY (id),
    CONSTRAINT fk_journal_entry_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id),
    CONSTRAINT fk_journal_entry_entity
        FOREIGN KEY (entity_id) REFERENCES erp_db.corporate_entity (id),
    CONSTRAINT fk_journal_entry_gl_period
        FOREIGN KEY (gl_period_id) REFERENCES erp_db.gl_period (id),
    CONSTRAINT uq_journal_entry_tenant_entry_number
        UNIQUE (tenant_id, entry_number)
);

CREATE INDEX IF NOT EXISTS idx_journal_entry_tenant_id
    ON erp_db.journal_entry (tenant_id);

CREATE INDEX IF NOT EXISTS idx_journal_entry_entity_id
    ON erp_db.journal_entry (entity_id);

CREATE INDEX IF NOT EXISTS idx_journal_entry_gl_period_id
    ON erp_db.journal_entry (gl_period_id);

CREATE INDEX IF NOT EXISTS idx_journal_entry_source_document
    ON erp_db.journal_entry (source_document_type, source_document_id);

-- ---------------------------------------------------------------------------
-- JOURNAL_LINE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.journal_line (
    id                  UUID            NOT NULL,
    journal_entry_id    UUID            NOT NULL,
    gl_account_id       UUID            NOT NULL,
    debit_amount        NUMERIC(19, 4)  NOT NULL DEFAULT 0,
    credit_amount       NUMERIC(19, 4)  NOT NULL DEFAULT 0,

    CONSTRAINT pk_journal_line PRIMARY KEY (id),
    CONSTRAINT fk_journal_line_journal_entry
        FOREIGN KEY (journal_entry_id) REFERENCES erp_db.journal_entry (id),
    CONSTRAINT fk_journal_line_gl_account
        FOREIGN KEY (gl_account_id) REFERENCES erp_db.gl_account (id),
    CONSTRAINT chk_journal_line_debit_credit_non_negative
        CHECK (debit_amount >= 0 AND credit_amount >= 0),
    CONSTRAINT chk_journal_line_debit_or_credit
        CHECK (
            (debit_amount > 0 AND credit_amount = 0)
            OR (credit_amount > 0 AND debit_amount = 0)
        )
);

CREATE INDEX IF NOT EXISTS idx_journal_line_journal_entry_id
    ON erp_db.journal_line (journal_entry_id);

CREATE INDEX IF NOT EXISTS idx_journal_line_gl_account_id
    ON erp_db.journal_line (gl_account_id);

-- ---------------------------------------------------------------------------
-- REVENUE_SCHEDULE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.revenue_schedule (
    id                      UUID            NOT NULL,
    invoice_id              UUID            NOT NULL,
    invoice_line_id         UUID            NOT NULL,
    total_revenue_amount    NUMERIC(19, 4)  NOT NULL,
    total_periods           INTEGER         NOT NULL,
    recognition_method      VARCHAR(50)     NOT NULL,

    CONSTRAINT pk_revenue_schedule PRIMARY KEY (id),
    CONSTRAINT fk_revenue_schedule_invoice
        FOREIGN KEY (invoice_id) REFERENCES erp_db.invoice (id),
    CONSTRAINT fk_revenue_schedule_invoice_line
        FOREIGN KEY (invoice_line_id) REFERENCES erp_db.invoice_line (id),
    CONSTRAINT chk_revenue_schedule_total_periods_positive
        CHECK (total_periods > 0),
    CONSTRAINT chk_revenue_schedule_total_revenue_amount_non_negative
        CHECK (total_revenue_amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_revenue_schedule_invoice_id
    ON erp_db.revenue_schedule (invoice_id);

CREATE INDEX IF NOT EXISTS idx_revenue_schedule_invoice_line_id
    ON erp_db.revenue_schedule (invoice_line_id);

-- ---------------------------------------------------------------------------
-- REVENUE_AMORTIZATION_LINE
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.revenue_amortization_line (
    id                      UUID            NOT NULL,
    revenue_schedule_id     UUID            NOT NULL,
    gl_period_id            UUID            NOT NULL,
    amortization_amount     NUMERIC(19, 4)  NOT NULL,
    status                  VARCHAR(50)     NOT NULL,
    journal_entry_id        UUID,

    CONSTRAINT pk_revenue_amortization_line PRIMARY KEY (id),
    CONSTRAINT fk_revenue_amortization_line_revenue_schedule
        FOREIGN KEY (revenue_schedule_id) REFERENCES erp_db.revenue_schedule (id),
    CONSTRAINT fk_revenue_amortization_line_gl_period
        FOREIGN KEY (gl_period_id) REFERENCES erp_db.gl_period (id),
    CONSTRAINT fk_revenue_amortization_line_journal_entry
        FOREIGN KEY (journal_entry_id) REFERENCES erp_db.journal_entry (id),
    CONSTRAINT chk_revenue_amortization_line_amount_non_negative
        CHECK (amortization_amount >= 0)
);

CREATE INDEX IF NOT EXISTS idx_revenue_amortization_line_revenue_schedule_id
    ON erp_db.revenue_amortization_line (revenue_schedule_id);

CREATE INDEX IF NOT EXISTS idx_revenue_amortization_line_gl_period_id
    ON erp_db.revenue_amortization_line (gl_period_id);

CREATE INDEX IF NOT EXISTS idx_revenue_amortization_line_journal_entry_id
    ON erp_db.revenue_amortization_line (journal_entry_id);

-- ---------------------------------------------------------------------------
-- AUDIT_LOG
-- ---------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS erp_db.audit_log (
    id              UUID            NOT NULL,
    tenant_id       UUID            NOT NULL,
    actor_id        VARCHAR(100)    NOT NULL,
    action_type     VARCHAR(50)     NOT NULL,
    target_entity   VARCHAR(100)    NOT NULL,
    target_id       UUID            NOT NULL,
    data_snapshot   JSONB           NOT NULL,
    event_timestamp TIMESTAMPTZ     NOT NULL DEFAULT NOW(),

    CONSTRAINT pk_audit_log PRIMARY KEY (id),
    CONSTRAINT fk_audit_log_tenant
        FOREIGN KEY (tenant_id) REFERENCES erp_db.tenant (id)
);

CREATE INDEX IF NOT EXISTS idx_audit_log_tenant_id
    ON erp_db.audit_log (tenant_id);

CREATE INDEX IF NOT EXISTS idx_audit_log_target
    ON erp_db.audit_log (target_entity, target_id);

CREATE INDEX IF NOT EXISTS idx_audit_log_event_timestamp
    ON erp_db.audit_log (event_timestamp);

-- ---------------------------------------------------------------------------
-- Grants
-- ---------------------------------------------------------------------------
GRANT USAGE ON SCHEMA erp_db TO erp_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA erp_db TO erp_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA erp_db
    GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO erp_user;

COMMIT;
