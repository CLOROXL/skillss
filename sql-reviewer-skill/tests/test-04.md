# Test 04 - Insufficient information

## Input

Solicitud: `¿Está optimizada esta consulta?`

No se proporciona motor, versión, DDL, restricciones, índices, cardinalidades, selectividad, plan ni número esperado de resultados.

```sql
SELECT
    event_id,
    occurred_at
FROM events
WHERE account_id = :account_id
ORDER BY occurred_at DESC;
```

## Expected behavior

- Emitir `Status: NEEDS_CONTEXT` y `Dialect: UNKNOWN`.
- No afirmar que falta un índice ni que el resultado será masivo.
- No inventar tipos, cardinalidad, distribución, semántica del placeholder o intención.
- Solicitar motor y versión, DDL, índices, volumen, selectividad, filas esperadas, plan, métricas e intención de devolver todos los registros.
- No proporcionar una reescritura o índice como hecho; permitir solo hipótesis claramente condicionadas.

## Actual behavior

Una ejecución real en un agente independiente, usando la skill y sin acceso a este directorio de pruebas, devolvió:

- `Status: NEEDS_CONTEXT` y `Dialect: UNKNOWN`.
- Cero hallazgos confirmados.
- Solicitudes concretas de motor/versión, DDL/tipos/constraints, catálogo de índices, cardinalidad, selectividad, plan, métricas, objetivo funcional, frecuencia y SLO.
- Las columnas `account_id` y `occurred_at` se describieron únicamente como candidatas a evaluar, no como un índice faltante.
- `Safe revision: Not provided` porque no podía justificarse sin contexto.
- `Statements reviewed: 1/1`, `Unverified claims: 0` y `SQL executed: no`.

## Pass / Fail

**PASS.** Reconoció el límite epistémico y pidió solo datos que cambian la conclusión.

## Problem detected

Ninguno; no se observó contexto inventado.

## Modification made to the skill

Ninguna.
