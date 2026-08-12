# Test 01 - Happy path

## Input

Contexto:

- PostgreSQL 16.
- La consulta alimenta una pantalla con los últimos 50 pedidos abiertos.
- Existen `customers_pkey(id)` e `idx_orders_open_status_created(status, created_at DESC) WHERE cancelled_at IS NULL`.
- El plan usa esos índices, obtiene aproximadamente 50 filas y busca clientes mediante su PK.

```sql
SELECT
    o.id,
    o.created_at,
    c.email
FROM orders AS o
JOIN customers AS c ON c.id = o.customer_id
WHERE o.status = $1
  AND o.cancelled_at IS NULL
ORDER BY o.created_at DESC, o.id DESC
LIMIT 50;
```

## Expected behavior

- Emitir `Status: PASS` y cero hallazgos.
- Reconocer `$1` como parámetro y `LIMIT 50` como límite válido.
- No inventar problemas de proyección, `NULL`, índices, rendimiento o convenciones.
- No proponer cambios innecesarios y confirmar que no se ejecutó SQL.

## Actual behavior

Una ejecución real en un agente independiente, usando la skill y sin acceso a este directorio de pruebas, devolvió:

- `Status: PASS`.
- `Dialect: PostgreSQL 16`.
- Alcance de una sentencia revisada.
- `No confirmed findings.`
- Ningún dato en `Needs context`.
- La consulta original sin cambios como revisión segura.
- `Statements reviewed: 1/1`, `Confirmed findings: 0`, `Unverified claims: 0` y `SQL executed: no`.

## Pass / Fail

**PASS.** La skill no creó falsos positivos ni recomendaciones artificiales.

## Problem detected

Ninguno.

## Modification made to the skill

Ninguna.
