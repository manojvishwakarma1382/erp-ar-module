-- ERP Accounts Receivable sample data (PostgreSQL 14+)
--
-- Prerequisites: run schema.sql first.
-- Execute:
--   psql -h localhost -p 5432 -U erp_user -d erp_db -f src/main/resources/db/sample_data.sql
--
-- Loads 30 rows per table, then applies sample UPDATE statements.

BEGIN;

-- Clear existing data (reverse dependency order)
TRUNCATE TABLE
    erp_db.revenue_amortization_line,
    erp_db.journal_line,
    erp_db.payment_allocation,
    erp_db.credit_memo_allocation,
    erp_db.revenue_schedule,
    erp_db.journal_entry,
    erp_db.invoice_line,
    erp_db.payment,
    erp_db.credit_memo,
    erp_db.invoice,
    erp_db.exchange_rate,
    erp_db.gl_period,
    erp_db.gl_account,
    erp_db.customer,
    erp_db.corporate_entity,
    erp_db.audit_log,
    erp_db.tax_configuration,
    erp_db.tenant
CASCADE;

-- ---------------------------------------------------------------------------
-- TENANT (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.tenant (id, name, status, created_at)
SELECT
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    'Tenant ' || i,
    CASE WHEN i % 7 = 0 THEN 'SUSPENDED' ELSE 'ACTIVE' END,
    TIMESTAMPTZ '2024-01-01 00:00:00+00' + (i || ' days')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- CORPORATE_ENTITY (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.corporate_entity (id, tenant_id, name, base_currency, parent_entity_id)
SELECT
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    'Corporate Entity ' || i,
    CASE WHEN i % 3 = 0 THEN 'EUR' WHEN i % 3 = 1 THEN 'USD' ELSE 'GBP' END,
    CASE
        WHEN i = 1 OR i % 5 = 0 THEN NULL
        ELSE ('22222222-2222-4222-a222-' || lpad(to_hex(i - 1), 12, '0'))::uuid
    END
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- CUSTOMER (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.customer (id, tenant_id, entity_id, account_number, legal_name, tax_identifier)
SELECT
    ('33333333-3333-4333-a333-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    'CUST-' || lpad(i::text, 5, '0'),
    'Customer Legal Name ' || i,
    'TAX-ID-' || lpad(i::text, 6, '0')
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- INVOICE (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.invoice (
    id, tenant_id, entity_id, customer_id, invoice_number, status,
    trx_currency, total_trx_amount, total_base_amount, outstanding_balance,
    issue_date, due_date
)
SELECT
    ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('33333333-3333-4333-a333-' || lpad(to_hex(i), 12, '0'))::uuid,
    'INV-' || lpad(i::text, 6, '0'),
    CASE
        WHEN i % 4 = 0 THEN 'PAID'
        WHEN i % 4 = 1 THEN 'DRAFT'
        WHEN i % 4 = 2 THEN 'APPROVED'
        ELSE 'PARTIALLY_PAID'
    END,
    CASE WHEN i % 3 = 0 THEN 'EUR' WHEN i % 3 = 1 THEN 'USD' ELSE 'GBP' END,
    (1000 + (i * 125.50))::numeric(19, 4),
    (950 + (i * 120.25))::numeric(19, 4),
    (500 + (i * 50.00))::numeric(19, 4),
    TIMESTAMPTZ '2025-01-01 00:00:00+00' + (i || ' days')::interval,
    TIMESTAMPTZ '2025-02-01 00:00:00+00' + (i || ' days')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- INVOICE_LINE (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.invoice_line (id, invoice_id, line_number, description, quantity, unit_price)
SELECT
    ('55555555-5555-4555-a555-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid,
    1,
    'Invoice line item ' || i,
    (1 + (i % 10))::numeric(19, 4),
    (100 + (i * 12.75))::numeric(19, 4)
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- TAX_CONFIGURATION (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.tax_configuration (id, tax_code, rate_percentage)
SELECT
    ('66666666-6666-4666-a666-' || lpad(to_hex(i), 12, '0'))::uuid,
    'TAX-' || lpad(i::text, 3, '0'),
    (5 + (i % 15))::numeric(19, 4)
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- GL_ACCOUNT (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.gl_account (id, entity_id, account_number, name, account_type, is_active)
SELECT
    ('77777777-7777-4777-a777-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    'GL-' || lpad(i::text, 5, '0'),
    'GL Account ' || i,
    CASE
        WHEN i % 4 = 0 THEN 'LIABILITY'
        WHEN i % 4 = 1 THEN 'ASSET'
        WHEN i % 4 = 2 THEN 'REVENUE'
        ELSE 'EXPENSE'
    END,
    i % 6 <> 0
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- GL_PERIOD (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.gl_period (id, entity_id, fiscal_year, fiscal_period, start_date, end_date, status)
SELECT
    ('88888888-8888-4888-a888-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    2024 + ((i - 1) / 12),
    ((i - 1) % 12) + 1,
    make_date(2024 + ((i - 1) / 12), ((i - 1) % 12) + 1, 1),
    (make_date(2024 + ((i - 1) / 12), ((i - 1) % 12) + 1, 1) + interval '1 month - 1 day')::date,
    CASE WHEN i % 5 = 0 THEN 'CLOSED' ELSE 'OPEN' END
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- EXCHANGE_RATE (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.exchange_rate (id, entity_id, from_currency, to_currency, rate, effective_start, effective_end)
SELECT
    ('99999999-9999-4999-a999-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    CASE WHEN i % 2 = 0 THEN 'USD' ELSE 'EUR' END,
    CASE WHEN i % 2 = 0 THEN 'EUR' ELSE 'USD' END,
    (0.85000000 + (i * 0.01000000))::numeric(19, 8),
    TIMESTAMPTZ '2025-01-01 00:00:00+00' + (i || ' days')::interval,
    CASE WHEN i % 6 = 0 THEN NULL ELSE TIMESTAMPTZ '2025-12-31 23:59:59+00' END
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- PAYMENT (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.payment (
    id, tenant_id, entity_id, customer_id, payment_ref, payment_method,
    currency, amount_trx, amount_base, unallocated_amount, payment_date
)
SELECT
    ('aaaaaaaa-aaaa-4aaa-aaaa-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('33333333-3333-4333-a333-' || lpad(to_hex(i), 12, '0'))::uuid,
    'PAY-' || lpad(i::text, 6, '0'),
    CASE
        WHEN i % 3 = 0 THEN 'WIRE'
        WHEN i % 3 = 1 THEN 'ACH'
        ELSE 'CARD'
    END,
    CASE WHEN i % 3 = 0 THEN 'EUR' WHEN i % 3 = 1 THEN 'USD' ELSE 'GBP' END,
    (800 + (i * 100.00))::numeric(19, 4),
    (780 + (i * 95.00))::numeric(19, 4),
    (100 + (i * 10.00))::numeric(19, 4),
    TIMESTAMPTZ '2025-03-01 00:00:00+00' + (i || ' days')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- PAYMENT_ALLOCATION (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.payment_allocation (
    id, payment_id, invoice_id, allocated_amount_trx, allocated_amount_base, allocated_at
)
SELECT
    ('bbbbbbbb-bbbb-4bbb-bbbb-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('aaaaaaaa-aaaa-4aaa-aaaa-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid,
    (200 + (i * 25.00))::numeric(19, 4),
    (190 + (i * 24.00))::numeric(19, 4),
    TIMESTAMPTZ '2025-04-01 00:00:00+00' + (i || ' days')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- CREDIT_MEMO (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.credit_memo (
    id, tenant_id, entity_id, customer_id, memo_number, status,
    total_amount_trx, remaining_amount_trx, issue_date
)
SELECT
    ('cccccccc-cccc-4ccc-cccc-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('33333333-3333-4333-a333-' || lpad(to_hex(i), 12, '0'))::uuid,
    'CM-' || lpad(i::text, 6, '0'),
    CASE WHEN i % 3 = 0 THEN 'APPLIED' WHEN i % 3 = 1 THEN 'DRAFT' ELSE 'APPROVED' END,
    (150 + (i * 15.00))::numeric(19, 4),
    (50 + (i * 5.00))::numeric(19, 4),
    TIMESTAMPTZ '2025-05-01 00:00:00+00' + (i || ' days')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- CREDIT_MEMO_ALLOCATION (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.credit_memo_allocation (
    id, credit_memo_id, invoice_id, applied_amount_trx, applied_at
)
SELECT
    ('dddddddd-dddd-4ddd-dddd-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('cccccccc-cccc-4ccc-cccc-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid,
    (75 + (i * 7.50))::numeric(19, 4),
    TIMESTAMPTZ '2025-06-01 00:00:00+00' + (i || ' days')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- JOURNAL_ENTRY (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.journal_entry (
    id, tenant_id, entity_id, gl_period_id, entry_number,
    source_document_type, source_document_id, posting_date, description
)
SELECT
    ('eeeeeeee-eeee-4eee-eeee-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('22222222-2222-4222-a222-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('88888888-8888-4888-a888-' || lpad(to_hex(i), 12, '0'))::uuid,
    'JE-' || lpad(i::text, 6, '0'),
    CASE WHEN i % 2 = 0 THEN 'INVOICE' ELSE 'PAYMENT' END,
    CASE
        WHEN i % 2 = 0 THEN ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid
        ELSE ('aaaaaaaa-aaaa-4aaa-aaaa-' || lpad(to_hex(i), 12, '0'))::uuid
    END,
    TIMESTAMPTZ '2025-07-01 00:00:00+00' + (i || ' days')::interval,
    'Journal entry for sample document ' || i
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- JOURNAL_LINE (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.journal_line (id, journal_entry_id, gl_account_id, debit_amount, credit_amount)
SELECT
    ('ffffffff-ffff-4fff-ffff-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('eeeeeeee-eeee-4eee-eeee-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('77777777-7777-4777-a777-' || lpad(to_hex(i), 12, '0'))::uuid,
    CASE WHEN i % 2 = 0 THEN (500 + (i * 10.00))::numeric(19, 4) ELSE 0::numeric(19, 4) END,
    CASE WHEN i % 2 = 1 THEN (500 + (i * 10.00))::numeric(19, 4) ELSE 0::numeric(19, 4) END
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- REVENUE_SCHEDULE (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.revenue_schedule (
    id, invoice_id, invoice_line_id, total_revenue_amount, total_periods, recognition_method
)
SELECT
    ('10101010-1010-4101-a101-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('55555555-5555-4555-a555-' || lpad(to_hex(i), 12, '0'))::uuid,
    (1000 + (i * 100.00))::numeric(19, 4),
    3 + (i % 10),
    CASE WHEN i % 2 = 0 THEN 'STRAIGHT_LINE' ELSE 'MILESTONE' END
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- REVENUE_AMORTIZATION_LINE (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.revenue_amortization_line (
    id, revenue_schedule_id, gl_period_id, amortization_amount, status, journal_entry_id
)
SELECT
    ('20202020-2020-4202-a202-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('10101010-1010-4101-a101-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('88888888-8888-4888-a888-' || lpad(to_hex(i), 12, '0'))::uuid,
    (100 + (i * 8.33))::numeric(19, 4),
    CASE WHEN i % 4 = 0 THEN 'POSTED' WHEN i % 4 = 1 THEN 'PENDING' ELSE 'SCHEDULED' END,
    CASE WHEN i % 3 = 0 THEN NULL ELSE ('eeeeeeee-eeee-4eee-eeee-' || lpad(to_hex(i), 12, '0'))::uuid END
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- AUDIT_LOG (30 rows)
-- ---------------------------------------------------------------------------
INSERT INTO erp_db.audit_log (
    id, tenant_id, actor_id, action_type, target_entity, target_id, data_snapshot, event_timestamp
)
SELECT
    ('30303030-3030-4303-a303-' || lpad(to_hex(i), 12, '0'))::uuid,
    ('11111111-1111-4111-a111-' || lpad(to_hex(i), 12, '0'))::uuid,
    'user-' || lpad(i::text, 4, '0'),
    CASE
        WHEN i % 4 = 0 THEN 'DELETE'
        WHEN i % 4 = 1 THEN 'CREATE'
        WHEN i % 4 = 2 THEN 'UPDATE'
        ELSE 'APPROVE'
    END,
    CASE WHEN i % 2 = 0 THEN 'INVOICE' ELSE 'PAYMENT' END,
    CASE
        WHEN i % 2 = 0 THEN ('44444444-4444-4444-a444-' || lpad(to_hex(i), 12, '0'))::uuid
        ELSE ('aaaaaaaa-aaaa-4aaa-aaaa-' || lpad(to_hex(i), 12, '0'))::uuid
    END,
    jsonb_build_object(
        'sequence', i,
        'note', 'Sample audit event ' || i,
        'changed_fields', jsonb_build_array('status', 'amount')
    ),
    TIMESTAMPTZ '2025-08-01 00:00:00+00' + (i || ' hours')::interval
FROM generate_series(1, 30) AS g(i);

-- ---------------------------------------------------------------------------
-- SAMPLE UPDATES
-- ---------------------------------------------------------------------------
UPDATE erp_db.tenant
SET status = 'ACTIVE', name = 'Tenant 1 (Updated)'
WHERE id = ('11111111-1111-4111-a111-' || lpad(to_hex(1), 12, '0'))::uuid;

UPDATE erp_db.corporate_entity
SET base_currency = 'USD', name = 'Corporate Entity 2 (Updated)'
WHERE id = ('22222222-2222-4222-a222-' || lpad(to_hex(2), 12, '0'))::uuid;

UPDATE erp_db.customer
SET legal_name = 'Customer Legal Name 3 (Updated)', tax_identifier = 'TAX-ID-UPD-003'
WHERE id = ('33333333-3333-4333-a333-' || lpad(to_hex(3), 12, '0'))::uuid;

UPDATE erp_db.invoice
SET status = 'APPROVED', outstanding_balance = 250.0000
WHERE id = ('44444444-4444-4444-a444-' || lpad(to_hex(4), 12, '0'))::uuid;

UPDATE erp_db.invoice_line
SET description = 'Updated invoice line item 5', unit_price = 999.9900
WHERE id = ('55555555-5555-4555-a555-' || lpad(to_hex(5), 12, '0'))::uuid;

UPDATE erp_db.tax_configuration
SET rate_percentage = 12.5000
WHERE id = ('66666666-6666-4666-a666-' || lpad(to_hex(6), 12, '0'))::uuid;

UPDATE erp_db.gl_account
SET is_active = FALSE, name = 'GL Account 7 (Deactivated)'
WHERE id = ('77777777-7777-4777-a777-' || lpad(to_hex(7), 12, '0'))::uuid;

UPDATE erp_db.gl_period
SET status = 'CLOSED'
WHERE id = ('88888888-8888-4888-a888-' || lpad(to_hex(8), 12, '0'))::uuid;

UPDATE erp_db.exchange_rate
SET rate = 1.12500000, effective_end = TIMESTAMPTZ '2026-12-31 23:59:59+00'
WHERE id = ('99999999-9999-4999-a999-' || lpad(to_hex(9), 12, '0'))::uuid;

UPDATE erp_db.payment
SET unallocated_amount = 0.0000, payment_method = 'WIRE'
WHERE id = ('aaaaaaaa-aaaa-4aaa-aaaa-' || lpad(to_hex(10), 12, '0'))::uuid;

UPDATE erp_db.payment_allocation
SET allocated_amount_trx = 300.0000, allocated_amount_base = 285.0000
WHERE id = ('bbbbbbbb-bbbb-4bbb-bbbb-' || lpad(to_hex(11), 12, '0'))::uuid;

UPDATE erp_db.credit_memo
SET status = 'APPLIED', remaining_amount_trx = 0.0000
WHERE id = ('cccccccc-cccc-4ccc-cccc-' || lpad(to_hex(12), 12, '0'))::uuid;

UPDATE erp_db.credit_memo_allocation
SET applied_amount_trx = 100.0000
WHERE id = ('dddddddd-dddd-4ddd-dddd-' || lpad(to_hex(13), 12, '0'))::uuid;

UPDATE erp_db.journal_entry
SET description = 'Updated journal entry description 14'
WHERE id = ('eeeeeeee-eeee-4eee-eeee-' || lpad(to_hex(14), 12, '0'))::uuid;

UPDATE erp_db.journal_line
SET debit_amount = 750.0000, credit_amount = 0.0000
WHERE id = ('ffffffff-ffff-4fff-ffff-' || lpad(to_hex(15), 12, '0'))::uuid;

UPDATE erp_db.revenue_schedule
SET recognition_method = 'STRAIGHT_LINE', total_periods = 12
WHERE id = ('10101010-1010-4101-a101-' || lpad(to_hex(16), 12, '0'))::uuid;

UPDATE erp_db.revenue_amortization_line
SET status = 'POSTED', amortization_amount = 250.0000
WHERE id = ('20202020-2020-4202-a202-' || lpad(to_hex(17), 12, '0'))::uuid;

UPDATE erp_db.audit_log
SET action_type = 'UPDATE',
    data_snapshot = jsonb_build_object('sequence', 18, 'note', 'Updated audit snapshot')
WHERE id = ('30303030-3030-4303-a303-' || lpad(to_hex(18), 12, '0'))::uuid;

COMMIT;
