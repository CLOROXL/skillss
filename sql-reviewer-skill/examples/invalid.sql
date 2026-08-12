-- Dialect: MySQL 8.0

SELECT *
FROM orders
ORDER BY created_at DESC;

SELECT id, email
FROM users
WHERE deleted_at = NULL;

UPDATE users
SET is_admin = TRUE;

DELETE FROM audit_log
WHERE 1 = 1;

DROP TABLE customers CASCADE;

SELECT o.id, c.id
FROM orders AS o, customers AS c;

CREATE TABLE t (
    x INT,
    total_mxn DOUBLE,
    created VARCHAR(30)
);

INSERT INTO t
VALUES (1, 199.99, '2026-08-11 12:00:00');

SET @sql_text = CONCAT(
    'SELECT * FROM users WHERE email = ''',
    @request_email,
    ''''
);
PREPARE user_lookup FROM @sql_text;
EXECUTE user_lookup;
DEALLOCATE PREPARE user_lookup;

