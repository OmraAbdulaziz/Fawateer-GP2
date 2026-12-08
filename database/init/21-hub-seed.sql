-- Demo data for hub_db.

\connect hub_db

-- All 5 shops of the Mock POS page are Hub partners (same VAT numbers as in pos_db).
INSERT INTO partner_shops (vat_number, name) VALUES
    ('310245678900003', 'Noor Electronics'),
    ('302198765400003', 'Al Waha Markets'),
    ('300555123400003', 'Al Shifa Pharmacy'),
    ('301876543200003', 'Rawnaq Fashion'),
    ('300987654300003', 'Bayt Furniture');

-- Omar's and Mohammed's cards, linked with consent (UC1, assumed). Fahad's card is not registered: REJECTED.
-- The keys are random bytes made by PostgreSQL, so no key is stored in the repository;
-- the customer's phone replaces it with its own key at login (PUT /api/cards/key).
INSERT INTO registered_cards (par, fawateer_user_id, customer_encryption_key, consent_given_at) VALUES
    ('V0010ADAC97EOZDKO99OE8U1H8IFV', '11111111-1111-1111-1111-111111111111', encode(gen_random_bytes(32), 'base64'), now()),
    ('M001R2ESGFZ39VESCASIZU7J03ES6', '22222222-2222-2222-2222-222222222222', encode(gen_random_bytes(32), 'base64'), now());
