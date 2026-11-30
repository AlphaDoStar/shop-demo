INSERT INTO wishlists (account_id, product_id)
SELECT id, $2
FROM accounts
WHERE nickname = $1 AND closed_at IS NULL
RETURNING product_id
