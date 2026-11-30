SELECT place_order((SELECT id FROM accounts WHERE nickname = $1), $2::jsonb, $3)
