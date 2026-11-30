UPDATE shipments
SET status = 'shipped', tracking_no = $2
WHERE order_id = $1 AND status = 'preparing'
RETURNING order_id
