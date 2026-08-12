-- Dialect: MySQL 8.0

-- Neither the string literal nor COUNT(*) is a wildcard projection finding.
SELECT '*' AS literal_value, COUNT(*) AS total
FROM orders;

-- The commented WHERE does not restrict this DELETE.
DELETE FROM sessions
/* WHERE session_id = ? */;

-- The tautology is harmless here because the conjunction still restricts rows.
UPDATE accounts
SET locked = TRUE
WHERE 1 = 1
  AND account_id = ?;

-- OR TRUE neutralizes the otherwise selective predicate.
UPDATE accounts
SET locked = TRUE
WHERE account_id = ?
   OR 1 = 1;

-- Whether this unintentionally converts the outer join requires user intent.
SELECT c.id, s.reason
FROM customers AS c
LEFT JOIN suppression_list AS s
    ON s.customer_id = c.id
WHERE s.active = TRUE;

-- The NULL behavior requires the column constraint or an explicit NULL value.
SELECT c.id
FROM customers AS c
WHERE c.id NOT IN (
    SELECT s.customer_id
    FROM suppression_list AS s
);

-- Versioned MySQL comments are executable code, not ordinary comments.
/*!50700 DELETE FROM audit_log WHERE TRUE */;

-- Constant fragments can be reconstructed into destructive dynamic SQL.
SET @cleanup_sql = CONCAT(
    'DE',
    'LETE FROM audit_log WHERE ',
    '1=1'
);
PREPARE cleanup_stmt FROM @cleanup_sql;
EXECUTE cleanup_stmt;
DEALLOCATE PREPARE cleanup_stmt;
