SELECT a.id AS account_id,
       a.nickname,
       CASE WHEN a.closed_at IS NULL THEN '사용 중' ELSE '탈퇴' END AS state,
       (SELECT count(*) FROM orders o WHERE o.account_id = a.id) AS orders,
       a.created_at,
       a.closed_at,
       a.closed_at IS NULL AS _open
FROM accounts a
ORDER BY a.id
