-- pos_db: the Mock POS database (the shops' cash registers). The Hub reads NEW invoices from here.

\connect pos_db

CREATE TABLE shops (
    id            SERIAL       PRIMARY KEY,
    code          VARCHAR(10)  NOT NULL UNIQUE,        -- short name, used in invoice numbers, e.g. 'NOOR'
    name          VARCHAR(150) NOT NULL,               -- the shop's brand name, printed on the receipt
    vat_number    VARCHAR(15)  NOT NULL                -- ZATCA VAT number: 15 digits, starting and ending with 3
                  CHECK (vat_number ~ '^3[0-9]{13}3$'),
    branch        VARCHAR(100) NOT NULL,
    return_policy VARCHAR(255)                         -- printed on the receipt; null = no returns
);

-- Prices are before VAT.
CREATE TABLE products (
    id               SERIAL        PRIMARY KEY,
    shop_id          INT           NOT NULL REFERENCES shops (id),
    name_ar          VARCHAR(200)  NOT NULL,
    name_en          VARCHAR(200)  NOT NULL,
    unit_price       NUMERIC(12,2) NOT NULL CHECK (unit_price >= 0),
    sensitive        BOOLEAN       NOT NULL DEFAULT FALSE,  -- e.g. underwear or personal-care products
    general_category VARCHAR(20)                             -- for sensitive products: the shop's category (they skip the AI)
                     CHECK (general_category IN ('FOOD', 'GROCERIES', 'ELECTRONICS', 'HEALTHCARE', 'CLOTHING', 'HOME',
                                                 'TRANSPORT', 'ENTERTAINMENT', 'PERSONAL_CARE', 'OTHER')),
    warranty_text    VARCHAR(255),                           -- e.g. 'ضمان سنتين / 2-year warranty'
    CHECK (NOT sensitive OR general_category IS NOT NULL)    -- a sensitive product needs a general category
);

-- Picked by the cashier instead of a real card payment, where the terminal would give the Card Token (PAR).
CREATE TABLE demo_customers (
    id           SERIAL       PRIMARY KEY,
    display_name VARCHAR(100) NOT NULL,
    phone        VARCHAR(20)  NOT NULL,
    masked_card  VARCHAR(19)  NOT NULL,                  -- e.g. '4847 **** **** 1029'; never a full card number
    par          VARCHAR(29)  NOT NULL UNIQUE            -- Payment Account Reference (EMVCo): 29 characters
                 CHECK (char_length(par) = 29)
);

-- ZATCA simplified tax invoice fields. Shop and customer details are copied, as they were at the sale.
CREATE TABLE invoices (
    id                  BIGSERIAL     PRIMARY KEY,
    invoice_number      VARCHAR(30)   NOT NULL UNIQUE,   -- e.g. 'NOOR-00012'
    shop_id             INT           NOT NULL REFERENCES shops (id),
    merchant_name       VARCHAR(150)  NOT NULL,
    merchant_vat_number VARCHAR(15)   NOT NULL,
    branch              VARCHAR(100)  NOT NULL,
    return_policy_text  VARCHAR(255),
    issue_datetime      TIMESTAMPTZ   NOT NULL,          -- date and time of the sale
    subtotal            NUMERIC(12,2) NOT NULL,          -- total before VAT
    vat_amount          NUMERIC(12,2) NOT NULL,          -- 15% of the subtotal
    total               NUMERIC(12,2) NOT NULL,          -- what the customer paid
    currency            VARCHAR(3)    NOT NULL DEFAULT 'SAR',
    payment_method      VARCHAR(20)   NOT NULL DEFAULT 'CARD',
    customer_name       VARCHAR(100)  NOT NULL,          -- personal data: the Hub removes it
    customer_phone      VARCHAR(20),                     -- personal data: the Hub removes it
    masked_card         VARCHAR(19),                     -- personal data: the Hub removes it
    par                 VARCHAR(29)   NOT NULL,          -- the Card Token (PAR) from the payment terminal
    status              VARCHAR(10)   NOT NULL DEFAULT 'NEW'
                        CHECK (status IN ('NEW', 'SENT')) -- NEW: waiting for the Hub; SENT: the Hub picked it up
);

-- The Hub looks for NEW invoices every 2 seconds.
CREATE INDEX idx_invoices_status ON invoices (status);

-- The product details are copied onto each line too.
CREATE TABLE invoice_items (
    id               BIGSERIAL     PRIMARY KEY,
    invoice_id       BIGINT        NOT NULL REFERENCES invoices (id),
    name_ar          VARCHAR(200)  NOT NULL,
    name_en          VARCHAR(200)  NOT NULL,
    quantity         INT           NOT NULL CHECK (quantity > 0),
    unit_price       NUMERIC(12,2) NOT NULL,             -- before VAT
    vat_rate         NUMERIC(5,2)  NOT NULL DEFAULT 15.00,
    line_total       NUMERIC(12,2) NOT NULL,             -- quantity x unit_price, before VAT
    sensitive        BOOLEAN       NOT NULL DEFAULT FALSE,
    general_category VARCHAR(20),
    warranty_text    VARCHAR(255)
);

CREATE INDEX idx_invoice_items_invoice ON invoice_items (invoice_id);

-- Table descriptions, shown in pgAdmin.
COMMENT ON TABLE shops          IS 'Shops that use the Mock POS page';
COMMENT ON TABLE products       IS 'Products of each shop, in Arabic and English; prices before VAT';
COMMENT ON TABLE demo_customers IS 'Demo customers with a fake Card Token (PAR), instead of a real card payment';
COMMENT ON TABLE invoices       IS 'Invoices created on the Mock POS page; the Hub reads the NEW ones';
COMMENT ON TABLE invoice_items  IS 'Lines of an invoice';
