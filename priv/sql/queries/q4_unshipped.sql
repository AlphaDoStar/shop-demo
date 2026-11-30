SELECT o.id AS order_id,
       a.nickname,
       pay.approved_at,
       now()::date - pay.approved_at::date AS waiting_days,
       CASE WHEN s.status = 'preparing' THEN '상품 준비 중' ELSE '배송 행 없음' END AS shipment
FROM orders o
JOIN accounts a   ON a.id = o.account_id
JOIN payments pay ON pay.order_id = o.id AND pay.status = 'approved'
LEFT JOIN shipments s ON s.order_id = o.id
WHERE o.cancelled_at IS NULL
  AND (s.order_id IS NULL OR s.status = 'preparing')
ORDER BY pay.approved_at
