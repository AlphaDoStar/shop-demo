INSERT INTO shipments (order_id, address)
VALUES ($1, $2)
RETURNING order_id
