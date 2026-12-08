-- Demo data for fawateer_db. Demo accounts (password Demo@1234): omar@example.com (Arabic, many receipts)
-- and mohammed@example.com (English, a few receipts; used to check users cannot see each other's data).
-- Dates are relative to the day the database is created, so "this month" and the 6-month trend have data.
-- Seed receipts have normal items only: sensitive items need the Hub's key, so they come through the live flow.

\connect fawateer_db

-- pgcrypto gives crypt(), used to store the demo password as a BCrypt hash.
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Fixed ids, because hub_db.registered_cards points to them.
INSERT INTO users (id, email, password_hash, full_name, preferred_language, card_linked) VALUES
    ('11111111-1111-1111-1111-111111111111', 'omar@example.com',   crypt('Demo@1234', gen_salt('bf', 10)), 'عمر السلامة',  'ar', TRUE),
    ('22222222-2222-2222-2222-222222222222', 'mohammed@example.com', crypt('Demo@1234', gen_salt('bf', 10)), 'Mohammed Aljaffan', 'en', TRUE);

-- Helper tables for this script only (TEMP tables are dropped automatically).
-- The shops are fictional; the first five are also the shops of the Mock POS page.
CREATE TEMP TABLE seed_shops (
    code          TEXT PRIMARY KEY,
    name          TEXT NOT NULL,
    vat_number    TEXT NOT NULL,
    branch        TEXT NOT NULL,
    return_policy TEXT,
    return_days   INT
);

INSERT INTO seed_shops VALUES
    ('NOOR',   'Noor Electronics',   '310245678900003', 'Riyadh - Al Olaya',       'الاسترجاع خلال 7 أيام مع الفاتورة الأصلية / Returns within 7 days with the original receipt', 7),
    ('WAHA',   'Al Waha Markets',    '302198765400003', 'Riyadh - Al Malqa',       NULL, NULL),
    ('SHIFA',  'Al Shifa Pharmacy',  '300555123400003', 'Riyadh - Al Nakheel',     NULL, NULL),
    ('RAWNAQ', 'Rawnaq Fashion',     '301876543200003', 'Riyadh - Hittin',         'الاستبدال أو الاسترجاع خلال 14 يومًا / Exchange or return within 14 days', 14),
    ('BAYT',   'Bayt Furniture',     '300987654300003', 'Riyadh - Al Yasmin',      'الاسترجاع خلال 15 يومًا / Returns within 15 days', 15),
    ('QAHWA',  'Qahwa Corner Cafe',  '311122233300003', 'Riyadh - Al Rabwa',       NULL, NULL),
    ('FUEL',   'Fuel Point Station', '312233344400003', 'Riyadh - King Fahd Road', NULL, NULL),
    ('CINEMA', 'Layali Cinema',      '313344455500003', 'Riyadh - Al Qirawan',     NULL, NULL),
    ('MANAR',  'Al Manar Trading',   '314455566600003', 'Riyadh - Al Aziziyah',    NULL, NULL);

CREATE TEMP TABLE seed_products (
    code          TEXT PRIMARY KEY,
    name_ar       TEXT NOT NULL,
    name_en       TEXT NOT NULL,
    unit_price    NUMERIC(12,2) NOT NULL,  -- before VAT
    warranty_text TEXT
);

INSERT INTO seed_products VALUES
    -- Noor Electronics
    ('LAPTOP',      'لابتوب لينوفو آيديا باد 5',      'Lenovo IdeaPad 5 Laptop',             2999.00, 'ضمان سنتين / 2-year warranty'),
    ('HEADPHONES',  'سماعات سوني لاسلكية WH-1000XM5', 'Sony WH-1000XM5 Wireless Headphones', 1199.00, 'ضمان سنة / 1-year warranty'),
    ('PHONE',       'آيفون 15 سعة 128 جيجا',          'iPhone 15 128GB',                     3299.00, 'ضمان سنتين / 2-year warranty'),
    ('MONITOR',     'شاشة سامسونج 27 بوصة',           'Samsung 27-inch Monitor',              749.00, 'ضمان 3 سنوات / 3-year warranty'),
    ('MOUSE',       'ماوس لوجيتك لاسلكي',             'Logitech Wireless Mouse',               89.00, 'ضمان سنة / 1-year warranty'),
    ('CHARGER',     'شاحن سامسونج سريع 25 واط',       'Samsung 25W Fast Charger',              79.00, NULL),
    ('CABLE',       'كيبل USB-C بطول 1 متر',          'USB-C Cable 1m',                        29.00, NULL),
    -- Al Waha Markets
    ('MILK',        'حليب المراعي كامل الدسم 2 لتر',  'Almarai Full Fat Milk 2L',              10.50, NULL),
    ('BREAD',       'خبز أبيض',                       'White Bread',                            5.50, NULL),
    ('RICE',        'أرز بسمتي 5 كجم',                'Basmati Rice 5kg',                      45.00, NULL),
    ('CHICKEN',     'دجاج طازج 1 كجم',                'Fresh Chicken 1kg',                     21.00, NULL),
    ('DATES',       'تمر سكري 1 كجم',                 'Sukkari Dates 1kg',                     35.00, NULL),
    ('OIL',         'زيت زيتون 1 لتر',                'Olive Oil 1L',                          32.00, NULL),
    ('EGGS',        'بيض 30 حبة',                     'Eggs 30 pcs',                           22.00, NULL),
    ('WATER',       'مياه شرب 330 مل × 40',           'Drinking Water 330ml x40',              19.00, NULL),
    ('COFFEE',      'قهوة عربية 250 جم',              'Arabic Coffee 250g',                    28.00, NULL),
    -- Al Shifa Pharmacy
    ('PANADOL',     'بنادول أدفانس 24 قرص',           'Panadol Advance 24 Tablets',             9.50, NULL),
    ('VITAMIN_D',   'فيتامين د3 5000 وحدة',           'Vitamin D3 5000 IU',                    45.00, NULL),
    ('BP_MONITOR',  'جهاز قياس ضغط الدم أومرون',      'Omron Blood Pressure Monitor',         189.00, 'ضمان سنتين / 2-year warranty'),
    ('SANITIZER',   'معقم يدين 500 مل',               'Hand Sanitizer 500ml',                  15.00, NULL),
    ('NIVEA',       'كريم نيفيا 200 مل',              'Nivea Cream 200ml',                     19.00, NULL),
    ('TOOTHPASTE',  'معجون أسنان سنسوداين',           'Sensodyne Toothpaste',                  16.00, NULL),
    -- Rawnaq Fashion
    ('THOBE',       'ثوب رجالي أبيض',                 'Men''s White Thobe',                   189.00, NULL),
    ('SHEMAGH',     'شماغ أحمر',                      'Red Shemagh',                          149.00, NULL),
    ('ABAYA',       'عباية سوداء',                    'Black Abaya',                          320.00, NULL),
    ('SHOES',       'حذاء رياضي',                     'Sports Shoes',                         279.00, NULL),
    ('SHIRT',       'قميص قطني',                      'Cotton Shirt',                          99.00, NULL),
    -- Bayt Furniture
    ('SOFA',        'كنب ثلاثي رمادي',                'Grey 3-Seater Sofa',                  2450.00, 'ضمان سنة / 1-year warranty'),
    ('TABLE',       'طاولة قهوة خشبية',               'Wooden Coffee Table',                  399.00, NULL),
    ('CHAIR',       'كرسي مكتب',                      'Office Chair',                         459.00, 'ضمان سنتين / 2-year warranty'),
    ('RUG',         'سجادة 2×3 م',                    'Rug 2x3 m',                            289.00, NULL),
    -- Qahwa Corner Cafe
    ('LATTE',       'قهوة لاتيه',                     'Latte',                                 18.00, NULL),
    ('CROISSANT',   'كرواسون زعتر',                   'Zaatar Croissant',                      12.00, NULL),
    ('DATE_CAKE',   'كيكة التمر',                     'Date Cake',                             16.00, NULL),
    -- Fuel Point Station (quantity = liters)
    ('PETROL',      'بنزين 91 (لتر)',                 'Petrol 91 (liter)',                      1.90, NULL),
    -- Layali Cinema
    ('TICKET',      'تذكرة سينما',                    'Cinema Ticket',                         45.00, NULL),
    ('POPCORN',     'فشار كبير',                      'Large Popcorn',                         25.00, NULL),
    -- Al Manar Trading (its receipts are left Uncategorized on purpose, to demo changing the category)
    ('STORAGE_BOX', 'صندوق تخزين بلاستيك',            'Plastic Storage Box',                   35.00, NULL),
    ('BATTERIES',   'بطاريات AA عدد 8',               'AA Batteries x8',                       24.00, NULL),
    ('GIFT_BAG',    'حقيبة هدايا',                    'Gift Bag',                              12.00, NULL),
    ('CARD',        'بطاقة تهنئة',                    'Greeting Card',                          8.00, NULL);

-- Receipts: days_ago + at_time give the purchase time, and the category is set as if the AI had run.
-- Totals start at 0 and are calculated from the items further down.
INSERT INTO receipts (id, user_id, source, merchant_name, merchant_vat_number, branch, issued_at,
                      return_policy_text, category, subtotal, vat_amount, total, currency, payment_method)
SELECT r.id, u.id, 'ZERO_TOUCH', s.name, s.vat_number, s.branch,
       (current_date - r.days_ago) + r.at_time::time,
       s.return_policy, r.category, 0, 0, 0, 'SAR', 'CARD'
FROM (VALUES
    -- Omar
    ( 1, 'omar@example.com',   'WAHA',     1, '20:15', 'GROCERIES'),
    ( 2, 'omar@example.com',   'QAHWA',    2, '09:10', 'FOOD'),
    ( 3, 'omar@example.com',   'BAYT',     3, '17:45', 'HOME'),
    ( 4, 'omar@example.com',   'NOOR',     5, '21:30', 'ELECTRONICS'),
    ( 5, 'omar@example.com',   'FUEL',     6, '13:05', 'TRANSPORT'),
    ( 6, 'omar@example.com',   'WAHA',     8, '19:00', 'GROCERIES'),
    ( 7, 'omar@example.com',   'RAWNAQ',  10, '18:20', 'CLOTHING'),
    ( 8, 'omar@example.com',   'QAHWA',   12, '20:40', 'FOOD'),
    ( 9, 'omar@example.com',   'SHIFA',   14, '16:30', 'HEALTHCARE'),
    (10, 'omar@example.com',   'WAHA',    15, '21:10', 'GROCERIES'),
    (11, 'omar@example.com',   'CINEMA',  18, '22:00', 'ENTERTAINMENT'),
    (12, 'omar@example.com',   'FUEL',    20, '12:45', 'TRANSPORT'),
    (13, 'omar@example.com',   'WAHA',    22, '19:30', 'GROCERIES'),
    (14, 'omar@example.com',   'MANAR',   25, '11:15', 'UNCATEGORIZED'),
    (15, 'omar@example.com',   'QAHWA',   28, '20:00', 'FOOD'),
    (16, 'omar@example.com',   'SHIFA',   31, '18:10', 'PERSONAL_CARE'),
    (17, 'omar@example.com',   'WAHA',    34, '19:45', 'GROCERIES'),
    (18, 'omar@example.com',   'FUEL',    37, '13:30', 'TRANSPORT'),
    (19, 'omar@example.com',   'NOOR',    40, '17:20', 'ELECTRONICS'),
    (20, 'omar@example.com',   'WAHA',    44, '21:00', 'GROCERIES'),
    (21, 'omar@example.com',   'CINEMA',  48, '20:30', 'ENTERTAINMENT'),
    (22, 'omar@example.com',   'QAHWA',   52, '10:40', 'FOOD'),
    (23, 'omar@example.com',   'WAHA',    55, '18:00', 'GROCERIES'),
    (24, 'omar@example.com',   'FUEL',    58, '12:20', 'TRANSPORT'),
    (25, 'omar@example.com',   'RAWNAQ',  63, '19:10', 'CLOTHING'),
    (26, 'omar@example.com',   'WAHA',    67, '20:50', 'GROCERIES'),
    (27, 'omar@example.com',   'SHIFA',   72, '16:45', 'HEALTHCARE'),
    (28, 'omar@example.com',   'QAHWA',   76, '21:20', 'FOOD'),
    (29, 'omar@example.com',   'WAHA',    81, '19:30', 'GROCERIES'),
    (30, 'omar@example.com',   'FUEL',    85, '13:00', 'TRANSPORT'),
    (31, 'omar@example.com',   'BAYT',    90, '18:40', 'HOME'),
    (32, 'omar@example.com',   'WAHA',    96, '20:10', 'GROCERIES'),
    (33, 'omar@example.com',   'CINEMA', 101, '22:15', 'ENTERTAINMENT'),
    (34, 'omar@example.com',   'FUEL',   108, '11:50', 'TRANSPORT'),
    (35, 'omar@example.com',   'WAHA',   115, '19:00', 'GROCERIES'),
    (36, 'omar@example.com',   'RAWNAQ', 122, '17:30', 'CLOTHING'),
    (37, 'omar@example.com',   'QAHWA',  130, '20:20', 'FOOD'),
    (38, 'omar@example.com',   'WAHA',   138, '18:50', 'GROCERIES'),
    (39, 'omar@example.com',   'MANAR',  146, '12:10', 'UNCATEGORIZED'),
    (40, 'omar@example.com',   'NOOR',   155, '19:40', 'ELECTRONICS'),
    (41, 'omar@example.com',   'WAHA',   163, '20:00', 'GROCERIES'),
    (42, 'omar@example.com',   'FUEL',   172, '13:20', 'TRANSPORT'),
    (43, 'omar@example.com',   'NOOR',   352, '18:30', 'ELECTRONICS'),  -- old purchase: its 1-year warranty ends soon
    -- Mohammed
    (44, 'mohammed@example.com', 'WAHA',     2, '18:00', 'GROCERIES'),
    (45, 'mohammed@example.com', 'NOOR',     9, '20:30', 'ELECTRONICS'),
    (46, 'mohammed@example.com', 'QAHWA',   30, '13:00', 'FOOD'),
    (47, 'mohammed@example.com', 'RAWNAQ',  60, '19:15', 'CLOTHING')
) AS r(id, email, shop, days_ago, at_time, category)
JOIN users u      ON u.email = r.email
JOIN seed_shops s ON s.code  = r.shop;

-- We inserted the ids ourselves, so move the id counter past them.
SELECT setval(pg_get_serial_sequence('receipts', 'id'), (SELECT max(id) FROM receipts));

-- Receipt items: (receipt id, product code, quantity).
INSERT INTO receipt_items (receipt_id, name_ar, name_en, quantity, unit_price, line_total, warranty_text)
SELECT i.receipt_id, p.name_ar, p.name_en, i.quantity, p.unit_price, i.quantity * p.unit_price, p.warranty_text
FROM (VALUES
    ( 1, 'MILK', 2), ( 1, 'BREAD', 1), ( 1, 'EGGS', 1), ( 1, 'DATES', 1),
    ( 2, 'LATTE', 2), ( 2, 'CROISSANT', 1),
    ( 3, 'CHAIR', 1), ( 3, 'RUG', 1),
    ( 4, 'MOUSE', 1), ( 4, 'CABLE', 2), ( 4, 'CHARGER', 1),
    ( 5, 'PETROL', 40),
    ( 6, 'RICE', 1), ( 6, 'CHICKEN', 2), ( 6, 'OIL', 1), ( 6, 'WATER', 1),
    ( 7, 'THOBE', 2), ( 7, 'SHEMAGH', 1),
    ( 8, 'LATTE', 1), ( 8, 'DATE_CAKE', 1),
    ( 9, 'PANADOL', 1), ( 9, 'VITAMIN_D', 1),
    (10, 'MILK', 2), (10, 'BREAD', 2), (10, 'COFFEE', 1),
    (11, 'TICKET', 2), (11, 'POPCORN', 1),
    (12, 'PETROL', 45),
    (13, 'CHICKEN', 1), (13, 'EGGS', 1), (13, 'DATES', 1), (13, 'WATER', 1),
    (14, 'STORAGE_BOX', 2), (14, 'BATTERIES', 1),
    (15, 'LATTE', 2), (15, 'CROISSANT', 2),
    (16, 'NIVEA', 1), (16, 'TOOTHPASTE', 2), (16, 'SANITIZER', 1),
    (17, 'RICE', 1), (17, 'OIL', 1), (17, 'MILK', 2), (17, 'BREAD', 1),
    (18, 'PETROL', 42),
    (19, 'LAPTOP', 1), (19, 'MOUSE', 1),
    (20, 'CHICKEN', 2), (20, 'EGGS', 1), (20, 'WATER', 1), (20, 'COFFEE', 1),
    (21, 'TICKET', 3), (21, 'POPCORN', 2),
    (22, 'LATTE', 1), (22, 'DATE_CAKE', 1),
    (23, 'MILK', 3), (23, 'BREAD', 2), (23, 'DATES', 1),
    (24, 'PETROL', 40),
    (25, 'ABAYA', 1), (25, 'SHIRT', 1),
    (26, 'RICE', 1), (26, 'CHICKEN', 2), (26, 'OIL', 1),
    (27, 'BP_MONITOR', 1), (27, 'PANADOL', 1),
    (28, 'LATTE', 3), (28, 'CROISSANT', 2),
    (29, 'EGGS', 1), (29, 'WATER', 2), (29, 'COFFEE', 1), (29, 'MILK', 2),
    (30, 'PETROL', 44),
    (31, 'SOFA', 1), (31, 'TABLE', 1),
    (32, 'CHICKEN', 1), (32, 'RICE', 1), (32, 'DATES', 1), (32, 'BREAD', 1),
    (33, 'TICKET', 2), (33, 'POPCORN', 1),
    (34, 'PETROL', 41),
    (35, 'MILK', 2), (35, 'EGGS', 1), (35, 'OIL', 1), (35, 'WATER', 1),
    (36, 'SHOES', 1), (36, 'SHIRT', 2),
    (37, 'LATTE', 2), (37, 'DATE_CAKE', 2),
    (38, 'RICE', 1), (38, 'CHICKEN', 2), (38, 'COFFEE', 1),
    (39, 'GIFT_BAG', 3), (39, 'CARD', 2),
    (40, 'MONITOR', 1), (40, 'CABLE', 1),
    (41, 'MILK', 1), (41, 'BREAD', 1), (41, 'EGGS', 1), (41, 'DATES', 1),
    (42, 'PETROL', 43),
    (43, 'HEADPHONES', 1),
    (44, 'MILK', 1), (44, 'BREAD', 1),
    (45, 'PHONE', 1),
    (46, 'LATTE', 2),
    (47, 'THOBE', 1)
) AS i(receipt_id, product, quantity)
JOIN seed_products p ON p.code = i.product;

-- Receipt totals from the items (VAT = 15% of the subtotal, rounded), then invoice numbers and Hub references.
UPDATE receipts r
SET subtotal   = t.subtotal,
    vat_amount = round(t.subtotal * 0.15, 2),
    total      = t.subtotal + round(t.subtotal * 0.15, 2)
FROM (SELECT receipt_id, sum(line_total) AS subtotal
      FROM receipt_items
      GROUP BY receipt_id) AS t
WHERE r.id = t.receipt_id;

UPDATE receipts
SET invoice_number = 'INV-' || to_char(issued_at, 'YYYYMMDD') || '-' || lpad(id::text, 4, '0'),
    hub_reference  = 'SEED-' || lpad(id::text, 4, '0');

-- Deadlines: in the real flow the AI reads the warranty and return texts; here the result is filled in directly.
-- Item warranties (1, 2 or 3 years from the purchase date).
INSERT INTO warranties (receipt_id, receipt_item_id, type, period_value, period_unit, end_date)
SELECT i.receipt_id, i.id, 'WARRANTY', y.years, 'YEAR',
       (r.issued_at::date + make_interval(years => y.years))::date
FROM receipt_items i
JOIN receipts r ON r.id = i.receipt_id
JOIN (VALUES ('ضمان سنة / 1-year warranty', 1),
             ('ضمان سنتين / 2-year warranty', 2),
             ('ضمان 3 سنوات / 3-year warranty', 3)) AS y(warranty_text, years)
  ON y.warranty_text = i.warranty_text;

-- Return periods of the shops that accept returns (7, 14 or 15 days).
INSERT INTO warranties (receipt_id, type, period_value, period_unit, end_date)
SELECT r.id, 'RETURN', s.return_days, 'DAY', r.issued_at::date + s.return_days
FROM receipts r
JOIN seed_shops s ON s.name = r.merchant_name
WHERE s.return_days IS NOT NULL;

-- Notifications for Omar, in Arabic (his preferred language).
INSERT INTO notifications (user_id, receipt_id, type, title, body, created_at)
SELECT r.user_id, r.id, 'NEW_RECEIPT', 'فاتورة جديدة',
       'وصلت فاتورة من ' || r.merchant_name || ' بمبلغ ' || to_char(r.total, 'FM999,990.00') || ' ر.س',
       r.issued_at + interval '5 seconds'
FROM receipts r
WHERE r.id IN (1, 3);

INSERT INTO notifications (user_id, receipt_id, type, title, body, created_at)
SELECT r.user_id, r.id, 'DEADLINE', 'مهلة الاسترجاع تقترب',
       'تنتهي مهلة الاسترجاع لمشترياتك من ' || r.merchant_name || ' بتاريخ ' || to_char(w.end_date, 'YYYY-MM-DD'),
       now() - interval '2 hours'
FROM receipts r
JOIN warranties w ON w.receipt_id = r.id AND w.type = 'RETURN'
WHERE r.id = 4;

-- That reminder was already sent, so the UC9 job must not send it again.
UPDATE warranties
SET reminder_sent_at = now() - interval '2 hours'
WHERE receipt_id = 4 AND type = 'RETURN';
