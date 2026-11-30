\set QUIET on
\pset footer off
SET TIME ZONE 'Asia/Seoul';

\set category  '음료'
\set nickname  '원희'
\set date_from '2026-11-01'
\set date_to   '2026-11-30'
\set top_n     3

\echo
\echo 'Q1. 카테고리:' :category
\echo
\set q `cat priv/sql/queries/q1_products.sql`
:q \bind :category '' '' \g

\echo
-- \echo '[Q2 중간] 주문 항목을 조인한 줄마다 같은 주문끼리 더한 총액(SUM … OVER)이 붙음'
SELECT o.id AS order_id,
       p.name AS product,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS line_total,
       SUM(oi.quantity * oi.unit_price) OVER (PARTITION BY o.id) AS order_total
FROM accounts a
JOIN orders o       ON o.account_id = a.id
JOIN order_items oi ON oi.order_id = o.id
JOIN products p     ON p.id = oi.product_id
WHERE a.nickname = :'nickname'
ORDER BY o.id, p.name;

\echo 'Q2. 계정별 주문 상세:' :nickname
\echo
\set q `cat priv/sql/queries/q2_account_orders.sql`
:q \bind :nickname \g

\echo
-- \echo '[Q3 중간] 승인된 결제의 주문 항목을 판매자·상품으로 묶은 합 (순위 매기기 전)'
SELECT s.name AS seller,
       p.name AS product,
       SUM(oi.quantity)                 AS sold,
       SUM(oi.quantity * oi.unit_price) AS revenue
FROM order_items oi
JOIN orders o     ON o.id = oi.order_id
JOIN payments pay ON pay.order_id = o.id AND pay.status = 'approved'
JOIN products p   ON p.id = oi.product_id
JOIN sellers s    ON s.id = p.seller_id
WHERE o.ordered_at >= :'date_from'::date
  AND o.ordered_at <  :'date_to'::date + 1
GROUP BY s.name, p.name
ORDER BY s.name, p.name;

\echo 'Q3. ' :date_from '~' :date_to '매출 TOP' :top_n
\echo
\set q `cat priv/sql/queries/q3_sales_top.sql`
:q \bind :date_from :date_to :top_n \g

\echo
-- \echo '[Q4 중간] 승인된 결제에 배송을 LEFT JOIN 한 직후 (배송이 없으면 배송 칸 NULL)'
\pset null '(NULL)'
SELECT o.id AS order_id,
       pay.status AS payment,
       s.order_id AS shipment_order_id,
       s.status   AS shipment_status
FROM orders o
JOIN payments pay ON pay.order_id = o.id AND pay.status = 'approved'
LEFT JOIN shipments s ON s.order_id = o.id
ORDER BY o.id;
\pset null ''

\echo 'Q4. 결제 완료 후 미배송 주문'
\echo
\set q `cat priv/sql/queries/q4_unshipped.sql`
:q \g
