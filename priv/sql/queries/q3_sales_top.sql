SELECT s.name AS seller,
       p.name AS product,
       SUM(oi.quantity)                 AS sold,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders o     ON o.id = oi.order_id
JOIN payments pay ON pay.order_id = o.id AND pay.status = 'approved'
JOIN products p   ON p.id = oi.product_id
JOIN sellers s    ON s.id = p.seller_id
WHERE o.ordered_at >= $1::date
  AND o.ordered_at <  $2::date + 1
GROUP BY s.name, p.name
ORDER BY revenue DESC, seller, product
LIMIT $3::int
