SELECT 'seller' AS kind, name FROM sellers
UNION ALL
SELECT 'category', name FROM categories
ORDER BY 1, 2
