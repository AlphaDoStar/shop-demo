SELECT o.id AS order_id,
       o.ordered_at::date AS ordered_on,
       CASE
         WHEN o.cancelled_at IS NOT NULL AND s.status = 'returned' THEN '반품'
         WHEN o.cancelled_at IS NOT NULL                          THEN '취소'
         WHEN pay.status = 'pending'                              THEN '결제 대기'
         WHEN s.order_id IS NULL                                  THEN '결제 완료'
         WHEN s.status = 'preparing'                              THEN '상품 준비 중'
         WHEN s.status = 'shipped'                                THEN '배송 중'
         WHEN s.status = 'delivered'                              THEN '배송 완료'
       END AS state,
       p.name AS product,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS line_total,
       SUM(oi.quantity * oi.unit_price) OVER (PARTITION BY o.id) AS order_total
FROM accounts a
JOIN orders o        ON o.account_id = a.id
JOIN order_items oi  ON oi.order_id = o.id
JOIN products p      ON p.id = oi.product_id
JOIN payments pay    ON pay.order_id = o.id
LEFT JOIN shipments s ON s.order_id = o.id
WHERE a.nickname = $1
ORDER BY o.ordered_at DESC, p.name
