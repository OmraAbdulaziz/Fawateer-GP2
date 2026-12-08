-- Demo data for pos_db: the same 5 fictional shops as in fawateer_db. Prices are before VAT.

\connect pos_db

-- Fixed ids, so the products below can point to them.
INSERT INTO shops (id, code, name, vat_number, branch, return_policy) VALUES
    (1, 'NOOR',   'Noor Electronics',  '310245678900003', 'Riyadh - Al Olaya',
        'الاسترجاع خلال 7 أيام مع الفاتورة الأصلية / Returns within 7 days with the original receipt'),
    (2, 'WAHA',   'Al Waha Markets',   '302198765400003', 'Riyadh - Al Malqa',   NULL),
    (3, 'SHIFA',  'Al Shifa Pharmacy', '300555123400003', 'Riyadh - Al Nakheel', NULL),
    (4, 'RAWNAQ', 'Rawnaq Fashion',    '301876543200003', 'Riyadh - Hittin',
        'الاستبدال أو الاسترجاع خلال 14 يومًا / Exchange or return within 14 days'),
    (5, 'BAYT',   'Bayt Furniture',    '300987654300003', 'Riyadh - Al Yasmin',
        'الاسترجاع خلال 15 يومًا / Returns within 15 days');

-- The ids above were given by hand, so the counter continues after them.
ALTER SEQUENCE shops_id_seq RESTART WITH 6;

-- 8 products per shop. Sensitive products have a general category, because they skip the AI.
INSERT INTO products (shop_id, name_ar, name_en, unit_price, sensitive, general_category, warranty_text) VALUES
    -- 1 = Noor Electronics
    (1, 'لابتوب لينوفو آيديا باد 5',          'Lenovo IdeaPad 5 Laptop',             2999.00, FALSE, NULL, 'ضمان سنتين / 2-year warranty'),
    (1, 'آيفون 15 سعة 128 جيجا',              'iPhone 15 128GB',                     3299.00, FALSE, NULL, 'ضمان سنتين / 2-year warranty'),
    (1, 'سماعات سوني لاسلكية WH-1000XM5',     'Sony WH-1000XM5 Wireless Headphones', 1199.00, FALSE, NULL, 'ضمان سنة / 1-year warranty'),
    (1, 'شاشة سامسونج 27 بوصة',               'Samsung 27-inch Monitor',              749.00, FALSE, NULL, 'ضمان 3 سنوات / 3-year warranty'),
    (1, 'ماوس لوجيتك لاسلكي',                 'Logitech Wireless Mouse',               89.00, FALSE, NULL, 'ضمان سنة / 1-year warranty'),
    (1, 'باور بانك أنكر 20000 مللي أمبير',     'Anker 20000mAh Power Bank',            149.00, FALSE, NULL, 'ضمان 18 شهرًا / 18-month warranty'),
    (1, 'شاحن سامسونج سريع 25 واط',           'Samsung 25W Fast Charger',              79.00, FALSE, NULL, NULL),
    (1, 'كيبل USB-C بطول 1 متر',              'USB-C Cable 1m',                        29.00, FALSE, NULL, NULL),
    -- 2 = Al Waha Markets
    (2, 'حليب المراعي كامل الدسم 2 لتر',      'Almarai Full Fat Milk 2L',              10.50, FALSE, NULL, NULL),
    (2, 'خبز أبيض',                           'White Bread',                            5.50, FALSE, NULL, NULL),
    (2, 'أرز بسمتي 5 كجم',                    'Basmati Rice 5kg',                      45.00, FALSE, NULL, NULL),
    (2, 'دجاج طازج 1 كجم',                    'Fresh Chicken 1kg',                     21.00, FALSE, NULL, NULL),
    (2, 'تمر سكري 1 كجم',                     'Sukkari Dates 1kg',                     35.00, FALSE, NULL, NULL),
    (2, 'زيت زيتون 1 لتر',                    'Olive Oil 1L',                          32.00, FALSE, NULL, NULL),
    (2, 'بيض 30 حبة',                         'Eggs 30 pcs',                           22.00, FALSE, NULL, NULL),
    (2, 'مياه شرب 330 مل × 40',               'Drinking Water 330ml x40',              19.00, FALSE, NULL, NULL),
    -- 3 = Al Shifa Pharmacy (2 sensitive products)
    (3, 'بنادول أدفانس 24 قرص',               'Panadol Advance 24 Tablets',             9.50, FALSE, NULL, NULL),
    (3, 'فيتامين د3 5000 وحدة',               'Vitamin D3 5000 IU',                    45.00, FALSE, NULL, NULL),
    (3, 'جهاز قياس ضغط الدم أومرون',          'Omron Blood Pressure Monitor',         189.00, FALSE, NULL, 'ضمان سنتين / 2-year warranty'),
    (3, 'معقم يدين 500 مل',                   'Hand Sanitizer 500ml',                  15.00, FALSE, NULL, NULL),
    (3, 'كريم نيفيا 200 مل',                  'Nivea Cream 200ml',                     19.00, FALSE, NULL, NULL),
    (3, 'معجون أسنان سنسوداين',               'Sensodyne Toothpaste',                  16.00, FALSE, NULL, NULL),
    (3, 'فوط صحية 20 قطعة',                   'Sanitary Pads 20 pcs',                  18.00, TRUE,  'PERSONAL_CARE', NULL),
    (3, 'اختبار حمل منزلي',                   'Home Pregnancy Test',                   25.00, TRUE,  'HEALTHCARE',    NULL),
    -- 4 = Rawnaq Fashion (1 sensitive product)
    (4, 'ثوب رجالي أبيض',                     'Men''s White Thobe',                   189.00, FALSE, NULL, NULL),
    (4, 'شماغ أحمر',                          'Red Shemagh',                          149.00, FALSE, NULL, NULL),
    (4, 'عباية سوداء',                        'Black Abaya',                          320.00, FALSE, NULL, NULL),
    (4, 'حذاء رياضي',                         'Sports Shoes',                         279.00, FALSE, NULL, NULL),
    (4, 'قميص قطني',                          'Cotton Shirt',                          99.00, FALSE, NULL, NULL),
    (4, 'جوارب قطنية 5 أزواج',                'Cotton Socks 5 pairs',                  39.00, FALSE, NULL, NULL),
    (4, 'حقيبة يد جلدية',                     'Leather Handbag',                      249.00, FALSE, NULL, NULL),
    (4, 'ملابس داخلية قطنية 3 قطع',           'Cotton Underwear 3-pack',               59.00, TRUE,  'CLOTHING',      NULL),
    -- 5 = Bayt Furniture
    (5, 'كنب ثلاثي رمادي',                    'Grey 3-Seater Sofa',                  2450.00, FALSE, NULL, 'ضمان سنة / 1-year warranty'),
    (5, 'طاولة قهوة خشبية',                   'Wooden Coffee Table',                  399.00, FALSE, NULL, NULL),
    (5, 'كرسي مكتب',                          'Office Chair',                         459.00, FALSE, NULL, 'ضمان سنتين / 2-year warranty'),
    (5, 'سجادة 2×3 م',                        'Rug 2x3 m',                            289.00, FALSE, NULL, NULL),
    (5, 'سرير مزدوج مع مرتبة',                'Double Bed with Mattress',            1890.00, FALSE, NULL, 'ضمان 5 سنوات / 5-year warranty'),
    (5, 'خزانة ملابس ببابين',                 '2-Door Wardrobe',                      899.00, FALSE, NULL, 'ضمان سنتين / 2-year warranty'),
    (5, 'مصباح أرضي',                         'Floor Lamp',                           179.00, FALSE, NULL, 'ضمان 6 أشهر / 6-month warranty'),
    (5, 'طقم وسائد 4 قطع',                    'Cushion Set 4 pcs',                     89.00, FALSE, NULL, NULL);

-- Fake Card Tokens (PAR). Omar and Mohammed are registered in the Hub, Fahad is not;
-- the POS itself never knows who uses Fawateer.
INSERT INTO demo_customers (display_name, phone, masked_card, par) VALUES
    ('Omar Alsalamah',    '0501234567', '4847 **** **** 1029', 'V0010ADAC97EOZDKO99OE8U1H8IFV'),
    ('Mohammed Aljaffan', '0559876543', '5297 **** **** 4410', 'M001R2ESGFZ39VESCASIZU7J03ES6'),
    ('Fahad Alotaibi',    '0533344455', '4103 **** **** 7781', 'V001CZ7QFOUMDGX17C4LV0K44MFYF');
