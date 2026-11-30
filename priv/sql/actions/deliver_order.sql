UPDATE shipments
SET status = 'delivered'
WHERE order_id = $1 AND status = 'shipped'
RETURNING order_id
