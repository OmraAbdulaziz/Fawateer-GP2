-- The three databases: pos_db (Mock POS page), hub_db (Hub) and fawateer_db (Fawateer backend).

CREATE DATABASE pos_db;
CREATE DATABASE hub_db;
CREATE DATABASE fawateer_db;

-- Saudi time (UTC+3) for every connection, so "today" and "this month" are correct.
ALTER DATABASE pos_db SET timezone TO 'Asia/Riyadh';
ALTER DATABASE hub_db SET timezone TO 'Asia/Riyadh';
ALTER DATABASE fawateer_db SET timezone TO 'Asia/Riyadh';
