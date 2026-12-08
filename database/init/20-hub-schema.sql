-- hub_db: the Hub, the neutral party between the shops and Fawateer (in real life e.g. ZATCA).

\connect hub_db

-- pgcrypto gives gen_random_bytes(), used by the seed to make the customers' encryption keys.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Shops that agreed to share their invoices through the Hub. A shop is known by its ZATCA VAT number.
CREATE TABLE partner_shops (
    id         SERIAL       PRIMARY KEY,
    vat_number VARCHAR(15)  NOT NULL UNIQUE,
    name       VARCHAR(150) NOT NULL,
    active     BOOLEAN      NOT NULL DEFAULT TRUE
);

-- Cards registered for Fawateer (UC1, assumed): the bank linked the card and gave the Hub its Card Token (PAR).
CREATE TABLE registered_cards (
    id                      SERIAL      PRIMARY KEY,
    par                     VARCHAR(29) NOT NULL UNIQUE CHECK (char_length(par) = 29),
    fawateer_user_id        UUID        NOT NULL,       -- the customer's id in Fawateer (another organization's id)
    customer_encryption_key VARCHAR(44) NOT NULL,       -- AES-256 key (32 bytes, Base64). Only the Hub and the
                                                        -- customer's phone have it; Fawateer's server never does.
    consent_given_at        TIMESTAMPTZ,                -- null = no consent: nothing is forwarded (PDPL)
    active                  BOOLEAN     NOT NULL DEFAULT TRUE
);

-- The Hub's delivery log: one row for every POS invoice it handled.
CREATE TABLE hub_invoices (
    id                  BIGSERIAL     PRIMARY KEY,
    pos_invoice_id      BIGINT        NOT NULL UNIQUE,  -- the invoice's id in pos_db (each invoice is handled once)
    invoice_number      VARCHAR(30)   NOT NULL,
    merchant_name       VARCHAR(150)  NOT NULL,
    total               NUMERIC(12,2) NOT NULL,
    par                 VARCHAR(29)   NOT NULL,         -- the Hub keeps the PAR; Fawateer never receives it
    status              VARCHAR(10)   NOT NULL CHECK (status IN ('FORWARDED', 'REJECTED')),
    reason              VARCHAR(200),                   -- why it was rejected, e.g. 'Card is not registered for Fawateer'
    hub_reference       UUID          UNIQUE,           -- the reference sent to Fawateer (FORWARDED only)
    fawateer_receipt_id BIGINT,                         -- the receipt id Fawateer answered with
    sent_payload        TEXT,                           -- exactly what left the Hub (no personal data, sensitive names encrypted)
    handled_at          TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE INDEX idx_hub_invoices_handled ON hub_invoices (handled_at DESC);

-- Table descriptions, shown in pgAdmin.
COMMENT ON TABLE partner_shops    IS 'Shops that share their invoices through the Hub';
COMMENT ON TABLE registered_cards IS 'Cards linked to Fawateer: Card Token (PAR), Fawateer user, encryption key, consent';
COMMENT ON TABLE hub_invoices     IS 'Delivery log: every POS invoice the Hub handled, FORWARDED or REJECTED';
