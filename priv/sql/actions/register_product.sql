WITH s AS (
  INSERT INTO sellers (name) VALUES ($1)
  ON CONFLICT ON CONSTRAINT seller_name_taken DO UPDATE SET name = EXCLUDED.name
  RETURNING id
), c AS (
  INSERT INTO categories (name) VALUES ($2)
  ON CONFLICT ON CONSTRAINT category_name_taken DO UPDATE SET name = EXCLUDED.name
  RETURNING id
)
INSERT INTO products (seller_id, category_id, name, price, stock)
SELECT s.id, c.id, $3, $4, $5
FROM s, c
RETURNING id
