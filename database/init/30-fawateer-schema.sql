-- fawateer_db: the Fawateer backend's own database.

\connect fawateer_db

CREATE TABLE users (
    id                    UUID         PRIMARY KEY DEFAULT gen_random_uuid(), -- UUID: the Hub stores this id, so it must not be guessable
    email                 VARCHAR(255) NOT NULL UNIQUE,
    password_hash         VARCHAR(100) NOT NULL,                  -- BCrypt hash, never the plain password
    full_name             VARCHAR(100) NOT NULL,
    preferred_language    VARCHAR(2)   NOT NULL DEFAULT 'ar'
                          CHECK (preferred_language IN ('ar', 'en')), -- push messages are written in this language
    card_linked           BOOLEAN      NOT NULL DEFAULT FALSE,    -- UC1 is assumed: the bank already linked the card
    consent_accepted_at   TIMESTAMPTZ,                             -- null until the user accepts the consent screen (PDPL)
    fcm_token             VARCHAR(512),                             -- the phone's Firebase token for push notifications
    notify_new_receipts   BOOLEAN      NOT NULL DEFAULT TRUE,      -- UC8 switch
    notify_deadlines      BOOLEAN      NOT NULL DEFAULT TRUE,      -- UC9 switch
    failed_login_attempts INT          NOT NULL DEFAULT 0,         -- 5 failures lock the account
    locked_until          TIMESTAMPTZ,                             -- the account is locked until this time
    created_at            TIMESTAMPTZ  NOT NULL DEFAULT now()
);

-- One purchase: from the Hub (ZERO_TOUCH), from a photo (SCANNED) or typed by the user (MANUAL).
CREATE TABLE receipts (
    id                  BIGSERIAL     PRIMARY KEY,
    user_id             UUID          NOT NULL REFERENCES users (id),
    source              VARCHAR(20)   NOT NULL CHECK (source IN ('ZERO_TOUCH', 'SCANNED', 'MANUAL')),
    hub_reference       VARCHAR(50)   UNIQUE,              -- Zero-Touch only: the Hub's id for this invoice
    invoice_number      VARCHAR(50),
    merchant_name       VARCHAR(150)  NOT NULL,
    merchant_vat_number VARCHAR(15),                       -- 15 digits; may be missing on a scanned receipt
    branch              VARCHAR(100),
    issued_at           TIMESTAMPTZ   NOT NULL,            -- date and time of the purchase
    subtotal            NUMERIC(12,2) NOT NULL,            -- total before VAT
    vat_amount          NUMERIC(12,2) NOT NULL,            -- 15% VAT
    total               NUMERIC(12,2) NOT NULL,            -- what the customer paid
    currency            CHAR(3)       NOT NULL DEFAULT 'SAR',
    payment_method      VARCHAR(20),
    return_policy_text  VARCHAR(255),                      -- the AI reads the return period from this text
    category            VARCHAR(20)   NOT NULL DEFAULT 'UNCATEGORIZED'
                        CHECK (category IN ('FOOD', 'GROCERIES', 'ELECTRONICS', 'HEALTHCARE', 'CLOTHING', 'HOME',
                                            'TRANSPORT', 'ENTERTAINMENT', 'PERSONAL_CARE', 'OTHER', 'UNCATEGORIZED')),
    image_path          VARCHAR(255),                      -- scanned receipts only: where the photo is stored
    created_at          TIMESTAMPTZ   NOT NULL DEFAULT now()
);

CREATE INDEX idx_receipts_user_date ON receipts (user_id, issued_at DESC);

CREATE TABLE receipt_items (
    id                BIGSERIAL     PRIMARY KEY,
    receipt_id        BIGINT        NOT NULL REFERENCES receipts (id),
    name_ar           VARCHAR(200),                       -- normal items: readable names
    name_en           VARCHAR(200),
    encrypted_name_ar TEXT,                               -- sensitive items: AES-256-GCM, Base64. Only the phone can read it.
    encrypted_name_en TEXT,
    sensitive         BOOLEAN       NOT NULL DEFAULT FALSE,
    general_category  VARCHAR(20)                          -- the shop's category for a sensitive item (it skips the AI)
                      CHECK (general_category IN ('FOOD', 'GROCERIES', 'ELECTRONICS', 'HEALTHCARE', 'CLOTHING', 'HOME',
                                                  'TRANSPORT', 'ENTERTAINMENT', 'PERSONAL_CARE', 'OTHER')),
    quantity          INT           NOT NULL CHECK (quantity > 0),
    unit_price        NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0), -- before VAT (Zero-Touch); as printed (added by the user)
    vat_rate          NUMERIC(5,2)  NOT NULL DEFAULT 15.00,            -- percent
    line_total        NUMERIC(12,2) NOT NULL,             -- quantity x unit_price
    warranty_text     VARCHAR(255),                       -- e.g. 'ضمان سنتين / 2-year warranty'; the AI reads it
    -- A normal item needs a readable name. A sensitive item needs an encrypted name.
    CHECK ((sensitive AND encrypted_name_ar IS NOT NULL)
        OR (NOT sensitive AND (name_ar IS NOT NULL OR name_en IS NOT NULL)))
);

CREATE INDEX idx_receipt_items_receipt ON receipt_items (receipt_id);

-- A deadline: the warranty of one item, or the return period of a whole receipt.
CREATE TABLE warranties (
    id               BIGSERIAL   PRIMARY KEY,
    receipt_id       BIGINT      NOT NULL REFERENCES receipts (id),
    receipt_item_id  BIGINT      REFERENCES receipt_items (id),    -- the covered item (WARRANTY); null for a RETURN period
    type             VARCHAR(10) NOT NULL CHECK (type IN ('WARRANTY', 'RETURN')),
    period_value     INT         NOT NULL CHECK (period_value > 0), -- e.g. 2
    period_unit      VARCHAR(5)  NOT NULL CHECK (period_unit IN ('DAY', 'MONTH', 'YEAR')), -- e.g. YEAR
    end_date         DATE        NOT NULL,                          -- purchase date + period (calculated in Java, not by the AI)
    reminder_sent_at TIMESTAMPTZ                                     -- set when the UC9 reminder is sent, so it is sent only once
);

CREATE INDEX idx_warranties_end_date ON warranties (end_date);

-- The in-app notification list (UC8 new receipt, UC9 deadline).
CREATE TABLE notifications (
    id         BIGSERIAL    PRIMARY KEY,
    user_id    UUID         NOT NULL REFERENCES users (id),
    receipt_id BIGINT       REFERENCES receipts (id),               -- the receipt to open when the user taps it
    type       VARCHAR(20)  NOT NULL CHECK (type IN ('NEW_RECEIPT', 'DEADLINE')),
    title      VARCHAR(150) NOT NULL,
    body       VARCHAR(300) NOT NULL,
    created_at TIMESTAMPTZ  NOT NULL DEFAULT now()
);

CREATE INDEX idx_notifications_user_date ON notifications (user_id, created_at DESC);

-- Table descriptions, shown in pgAdmin.
COMMENT ON TABLE users         IS 'Customers of the Fawateer mobile application';
COMMENT ON TABLE receipts      IS 'Purchases: Zero-Touch receipts from the Hub, and paper receipts the user added (scanned or typed)';
COMMENT ON TABLE receipt_items IS 'Lines of a receipt; sensitive item names are stored encrypted';
COMMENT ON TABLE warranties    IS 'Warranty and return deadlines, used for countdowns and UC9 reminders';
COMMENT ON TABLE notifications IS 'In-app notification list (new receipts and deadline reminders)';
