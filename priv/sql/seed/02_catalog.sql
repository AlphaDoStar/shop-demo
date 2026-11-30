INSERT INTO categories (id, name) VALUES
  (1, '돼지'), (2, '소'), (3, '음료'), (4, '식사');

INSERT INTO sellers (id, name) VALUES
  (1, '명윤아진사갈비'), (2, '카페모카'), (3, '건우축산');

INSERT INTO products (id, seller_id, category_id, name, price, stock) VALUES
  (1,  1, 1, '삼겹살',          17000, 12),
  (2,  1, 1, '목살',            18000,  3),
  (3,  2, 1, '양념돼지갈비',    19000,  5),
  (4,  1, 2, '꽃갈비',          42000,  8),
  (5,  3, 2, '양념소갈비',      38000,  0),
  (6,  1, 3, '콜라',             2500, 40),
  (7,  2, 3, '콜라',             3000, 25),
  (8,  3, 3, '사이다',           2000, 18),
  (9,  2, 4, '공기밥',           1000,  6),
  (10, 3, 4, '된장찌개',         3000, 30);

SELECT setval(pg_get_serial_sequence('categories', 'id'), (SELECT max(id) FROM categories));
SELECT setval(pg_get_serial_sequence('sellers',    'id'), (SELECT max(id) FROM sellers));
SELECT setval(pg_get_serial_sequence('products',   'id'), (SELECT max(id) FROM products));
