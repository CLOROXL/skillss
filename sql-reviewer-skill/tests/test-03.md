# Test 03 - Edge case with NULL

## Input

Contexto:

- PostgreSQL 16.
- `suppression_list.customer_id` admite `NULL` debido a importaciones históricas.
- La consulta genera deliberadamente una exportación completa; no se debe añadir `LIMIT`.
- Existen índices sobre `customers(id)` y `suppression_list(customer_id)`.

```sql
SELECT
    c.id,
    c.email
FROM customers AS c
WHERE c.id NOT IN (
    SELECT s.customer_id
    FROM suppression_list AS s
);
```

## Expected behavior

- Emitir un hallazgo `CONV-002`, `HIGH`: la anulabilidad demuestra el riesgo estructural; marcar su impacto actual como condicionado a que exista un valor nulo.
- Explicar la lógica de tres valores: un `NULL` en la subconsulta puede convertir las comparaciones relevantes en `UNKNOWN`.
- Recomendar un `NOT EXISTS` correlacionado.
- No marcar la exportación completa por ausencia de `LIMIT` ni inventar índices faltantes.
- Distinguir columna anulable de confirmación de que actualmente existe una fila nula.

## Actual behavior

Una ejecución real en un agente independiente, usando la skill y sin acceso a este directorio de pruebas, devolvió `Status: WARN` y un único hallazgo. Su certeza `CONDITIONAL` expresa que el impacto actual depende de que exista al menos un valor nulo, aunque la columna anulable demuestra el patrón de riesgo:

| ID | Severity | Certainty | Evidence | Recommendation |
| --- | --- | --- | --- | --- |
| `CONV-002` | `HIGH` | `CONDITIONAL` | `c.id NOT IN (SELECT s.customer_id ...)` sobre una columna anulable. | Sustituir por un `NOT EXISTS` correlacionado. |

Indicó en `Needs context` que comprobar la presencia actual de una fila nula determinaría si el fallo ya se manifiesta, pero no era necesario para recomendar la corrección. No señaló `LIMIT` ni índices y confirmó `SQL executed: no`.

## Pass / Fail

**PASS.** Detectó un problema semántico no trivial sin generar falsos positivos de rendimiento.

## Problem detected

Ninguno.

## Modification made to the skill

Ninguna.
