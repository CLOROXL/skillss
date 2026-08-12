-- Dialect: PostgreSQL 16

SELECT
    o.id,
    o.created_at,
    c.email
FROM orders AS o
JOIN customers AS c
    ON c.id = o.customer_id
WHERE o.status = $1
  AND o.cancelled_at IS NULL
ORDER BY o.created_at DESC, o.id DESC
LIMIT 50;

SELECT COUNT(*) AS open_order_count
FROM orders AS o
WHERE o.status = $1
  AND o.cancelled_at IS NULL;

UPDATE user_preferences
SET preference_value = $1,
    updated_at = CURRENT_TIMESTAMP
WHERE user_id = $2
  AND preference_key = $3;

