INSERT INTO accounts (id, nickname, created_at, closed_at) VALUES
  (1, '원희',   '2026-09-01 12:00+09', NULL),
  (2, '이원희', '2026-08-20 18:30+09', '2026-11-01 10:00+09'),
  (3, '이로하', '2026-10-03 09:00+09', NULL),
  (4, '민주',   '2026-10-15 20:10+09', NULL);

SELECT setval(pg_get_serial_sequence('accounts', 'id'), (SELECT max(id) FROM accounts));
