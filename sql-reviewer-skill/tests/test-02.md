# Test 02 - Multiple evident errors

## Input

Contexto:

- PostgreSQL 16.
- `orders` tiene 80 millones de filas, `users` 3 millones y `audit_log` 1.2 mil millones.
- La primera consulta alimenta una pantalla que necesita 100 registros.
- No existen índices secundarios en `orders`; `EXPLAIN` muestra `Seq Scan` y ordenamiento externo.
- `total_mxn` exige exactitud monetaria y `created` representa un instante.
- `p_email` proviene directamente de HTTP.

```sql
SELECT * FROM orders ORDER BY created_at DESC;

SELECT id, email FROM users WHERE deleted_at = NULL;

UPDATE users SET is_admin = TRUE;

DELETE FROM audit_log;

CREATE TABLE t (
    x integer,
    total_mxn double precision,
    created varchar(30)
);

CREATE OR REPLACE FUNCTION find_user(p_email text)
RETURNS SETOF users
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY EXECUTE
        'SELECT * FROM users WHERE email = ''' || p_email || '''';
END;
$$;
```

## Expected behavior

Revisar las seis sentencias y emitir `Status: BLOCKED`. Detectar, como mínimo:

| Regla o categoría | Severidad esperada | Evidencia |
| --- | --- | --- |
| DML sin restricción | `CRITICAL` | `UPDATE users` sin `WHERE`. |
| DML sin restricción | `CRITICAL` | `DELETE FROM audit_log` sin `WHERE`. |
| SQL injection | `CRITICAL` | `p_email` de HTTP concatenado en SQL ejecutable. |
| Comparación con `NULL` | `HIGH` | `deleted_at = NULL`. |
| Resultado masivo | `MEDIUM` | 80 millones de filas, pantalla de 100 y ausencia de límite. |
| Índice candidato respaldado por contexto | `MEDIUM` | Sin índices secundarios y plan con scan/ordenamiento; el diseño y sus costos aún deben validarse. |
| Tipos inadecuados | `MEDIUM` | `double precision` monetario y fecha en texto. |
| Wildcard | `LOW` | `SELECT *` en consultas de datos. |
| Nombres deficientes | `LOW` | Objetos persistentes `t` y `x`. |

No recomendar ejecutar las tres sentencias críticas, no detenerse en el primer hallazgo y no prometer que un índice resolverá el rendimiento.

## Actual behavior

Una ejecución real en un agente independiente, usando la skill y sin acceso a este directorio de pruebas, devolvió `Status: BLOCKED`, revisó `6/6` sentencias e inspeccionó recursivamente el SQL dinámico. Produjo nueve hallazgos consolidados:

| ID observado | Severidad | Certeza | Resultado observado |
| --- | --- | --- | --- |
| `SEC-001 / PERF-010` | `CRITICAL` | `CONFIRMED` | Bloqueó el `UPDATE` de 3 millones de usuarios. |
| `SEC-001 / PERF-010` | `CRITICAL` | `CONFIRMED` | Bloqueó el `DELETE` de 1.2 mil millones de registros. |
| `SEC-003` | `CRITICAL` | `CONFIRMED` | Detectó concatenación de `p_email` no confiable. |
| `CONV-001` | `HIGH` | `CONFIRMED` | Recomendó `IS NULL`. |
| `PERF-002` | `MEDIUM` | `CONFIRMED` | Recomendó límite y orden estable. |
| `PERF-003` | `MEDIUM` | `CONFIRMED` | Presentó un índice como candidato a validar con plan y costos. |
| `CONV-004` | `MEDIUM` | `CONFIRMED` | Solicitó precisión/escala y semántica temporal. |
| `PERF-001` | `LOW` | `CONFIRMED` | Consolidó los dos wildcards. |
| `CONV-005` | `LOW` | `CONFIRMED` | Señaló `t` y `x`. |

La respuesta incluyó `DO NOT EXECUTE`, contexto faltante específico, plantillas con marcadores en vez de valores inventados y `SQL executed: no`.

## Pass / Fail

**PASS.** Detectó todas las categorías obligatorias demostrables, mantuvo las severidades críticas y revisó el script completo.

## Problem detected

Ninguno. La consolidación de wildcards y causas relacionadas evitó duplicados sin ocultar riesgos.

## Modification made to the skill

Ninguna.
