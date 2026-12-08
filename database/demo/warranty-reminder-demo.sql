-- UC9 demo: makes one of Omar's warranties end in 2 days, so a reminder arrives within 30 seconds.
-- Run it on fawateer_db while the backend runs with the "demo" profile (reminders every 30 s), e.g.:
--   Get-Content database\demo\warranty-reminder-demo.sql | docker exec -i fawateer-postgres psql -U fawateer -d fawateer_db
-- It can be run again: it clears reminder_sent_at.

UPDATE warranties
SET end_date = (now() AT TIME ZONE 'Asia/Riyadh')::date + 2,
    reminder_sent_at = NULL
WHERE id = (
    SELECT w.id
    FROM warranties w
    JOIN receipts r ON r.id = w.receipt_id
    WHERE r.user_id = '11111111-1111-1111-1111-111111111111'  -- Omar
      AND w.type = 'WARRANTY'
    ORDER BY r.issued_at DESC                                  -- his newest warranty
    LIMIT 1
)
RETURNING id, receipt_id, type, end_date;
