INSERT INTO accounts (nickname)
VALUES ($1)
RETURNING id
