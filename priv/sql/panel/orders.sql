SELECT o.id AS order_id,
       a.nickname,
       o.ordered_at,
       string_agg(p.name || ' ×' || oi.quantity, ', ' ORDER BY p.name) AS items,
       SUM(oi.quantity * oi.unit_price) AS total,
       pay.method,
       CASE
         WHEN o.cancelled_at IS NOT NULL AND s.status = 'returned' THEN '반품'
         WHEN o.cancelled_at IS NOT NULL                          THEN '취소'
         WHEN pay.status = 'pending'                              THEN '결제 대기'
         WHEN s.order_id IS NULL                                  THEN '결제 완료'
         WHEN s.status = 'preparing'                              THEN '상품 준비 중'
         WHEN s.status = 'shipped'                                THEN '배송 중'
         WHEN s.status = 'delivered'                              THEN '배송 완료'
       END AS state,
       CASE
         WHEN o.cancelled_at IS NOT NULL THEN 'closed'
         WHEN pay.status = 'pending'     THEN 'pending'
         WHEN s.order_id IS NULL         THEN 'paid'
         ELSE s.status
       END AS _step
FROM orders o
JOIN accounts a      ON a.id = o.account_id
JOIN order_items oi  ON oi.order_id = o.id
JOIN products p      ON p.id = oi.product_id
JOIN payments pay    ON pay.order_id = o.id
LEFT JOIN shipments s ON s.order_id = o.id
GROUP BY o.id, a.nickname, pay.method, pay.status, s.order_id, s.status
ORDER BY o.id DESC
