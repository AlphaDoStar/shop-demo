INSERT INTO orders (id, account_id, ordered_at, cancelled_at) VALUES
  (1, 2, '2026-10-05 10:00+09', NULL),
  (2, 1, '2026-11-02 21:10+09', NULL),
  (3, 3, '2026-11-10 08:30+09', NULL),
  (4, 4, '2026-11-15 13:00+09', NULL),
  (5, 1, '2026-11-20 22:45+09', NULL),
  (6, 3, '2026-11-22 09:15+09', NULL),
  (7, 4, '2026-11-12 19:20+09', '2026-11-18 11:00+09'),
  (8, 1, '2026-11-25 23:00+09', '2026-11-26 09:00+09');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
  (1, 6, 2,  2500),
  (2, 1, 1, 16000),
  (2, 6, 3,  2500),
  (3, 2, 1, 18000),
  (3, 4, 1, 42000),
  (4, 9, 1,  1000),
  (5, 3, 1, 19000),
  (5, 7, 2,  3000),
  (6, 8, 2,  2000),
  (7, 10, 3, 3000),
  (8, 4, 2, 42000);

INSERT INTO payments (order_id, method, status, approved_at, refunded_at) VALUES
  (1, 'card',     'approved', '2026-10-05 10:01+09', NULL),
  (2, 'easy_pay', 'approved', '2026-11-02 21:11+09', NULL),
  (3, 'card',     'approved', '2026-11-10 08:31+09', NULL),
  (4, 'card',     'approved', '2026-11-15 13:01+09', NULL),
  (5, 'easy_pay', 'approved', '2026-11-20 22:46+09', NULL),
  (6, 'transfer', 'pending',  NULL,                  NULL),
  (7, 'card',     'approved', '2026-11-12 19:21+09', NULL),
  (8, 'card',     'refunded', '2026-11-25 23:01+09', '2026-11-26 09:00+09');

INSERT INTO shipments (order_id, address, status, tracking_no) VALUES
  (1, '서울 동대문구 서울시립대로 163', 'delivered', '6012-3344-0001'),
  (2, '서울 동대문구 서울시립대로 163', 'delivered', '6012-3344-0002'),
  (3, '부산 해운대구 해운대해변로 264', 'shipped',   '6012-3344-0003'),
  (5, '서울 동대문구 서울시립대로 163', 'preparing', NULL),
  (7, '인천 중구 월미문화로 36',        'returned',  '6012-3344-0007');

UPDATE payments SET status = 'refunded', refunded_at = '2026-11-18 11:00+09' WHERE order_id = 7;

INSERT INTO wishlists (account_id, product_id) VALUES
  (1, 5), (1, 9), (3, 5), (4, 2);

SELECT setval(pg_get_serial_sequence('orders', 'id'), (SELECT max(id) FROM orders));
