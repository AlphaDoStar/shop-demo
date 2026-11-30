SELECT p.id,
       p.name  AS product,
       c.name  AS category,
       s.name  AS seller,
       p.price,
       p.stock,
       (SELECT count(*) FROM wishlists w WHERE w.product_id = p.id) AS wishes
FROM products p
JOIN categories c ON c.id = p.category_id
JOIN sellers    s ON s.id = p.seller_id
WHERE ($1 = '' OR c.name = $1)
  AND ($2 = '' OR s.name = $2)
  AND ($3 = '' OR p.name ILIKE '%' || $3 || '%')
ORDER BY c.name, p.price
