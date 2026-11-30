UPDATE payments pay
SET status = 'approved', approved_at = now()
FROM orders o
WHERE pay.order_id = $1
  AND o.id = pay.order_id
  AND pay.status = 'pending'
  AND o.cancelled_at IS NULL
RETURNING pay.order_id
