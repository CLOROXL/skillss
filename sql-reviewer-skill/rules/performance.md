# Performance rules

Aplicar estas reglas sin inventar tamaño de tablas, distribución, índices ni planes. Distinguir un defecto confirmado de una hipótesis que requiere medición.

## Rule catalog

### PERF-001 - Wildcard projection

- **Trigger:** usar `*` o `alias.*` en cualquier lista de proyección que materialice o propague columnas, incluidas consultas superiores, CTE, subconsultas derivadas, vistas, CTAS e `INSERT ... SELECT`.
- **Severity:** `LOW` por defecto; `MEDIUM` cuando el contexto demuestra tablas anchas, joins amplios, transferencia costosa o un contrato de salida estable.
- **Exclude:** `COUNT(*)`, `EXISTS (SELECT *)`, una cadena `'*'`, comentarios y operadores distintos del dialecto.
- **Recommendation:** enumerar solo las columnas necesarias. No inventar la lista; pedir esquema si no está disponible.

### PERF-002 - Potentially massive unbounded result

- **Trigger:** una consulta superior devuelve filas detalladas sin `LIMIT`, `TOP`, `FETCH FIRST/NEXT` o equivalente y además existe evidencia de alcance masivo: cardinalidad conocida como grande, estimación alta, producto cartesiano demostrado o contexto que exige una respuesta acotada.
- **Severity:** `MEDIUM`; elevar a `HIGH` si el contexto demuestra agotamiento de memoria, red o servicio crítico. Una lectura de tabla base sin `WHERE` y sin cardinalidad solo justifica una pregunta en `Needs context`, no un defecto confirmado.
- **Exclude:** agregación sin `GROUP BY` que devuelve una fila, comprobaciones de existencia, subconsultas cuyo consumidor limita el resultado, exportaciones completas explícitas con estrategia de lotes, y consultas con un límite equivalente del dialecto.
- **Insufficient context:** si hay un predicado pero no se conoce cardinalidad, pedir estimación o plan; no afirmar que el resultado será masivo.
- **Recommendation:** limitar, paginar de forma estable o procesar por lotes según la intención.

### PERF-003 - Missing-index claim or index candidate

- **Confirmed trigger:** el esquema o catálogo suministrado demuestra que no existe un índice útil y un plan o volumen demuestra un acceso costoso sobre columnas de filtro, join u orden.
- **Confirmed severity:** `MEDIUM`; elevar a `HIGH` solo con impacto crítico medido.
- **Candidate state:** sin catálogo o plan, se puede emitir `INFO`, `CONDITIONAL`, con la etiqueta exacta `index candidate` cuando el patrón de acceso sea visible; colocar en `Needs context` el catálogo, selectividad y plan necesarios. No escribir "falta un índice" como hecho.
- **Recommendation:** medir con `EXPLAIN`, comprobar selectividad y frecuencia, y considerar un índice cuya columna inicial respete igualdad, después rango y orden. Evaluar costo de escritura, tamaño y redundancia antes de crearlo.

### PERF-004 - Non-sargable or implicitly converted predicate

- **Trigger:** aplicar una función, cálculo o conversión a la columna filtrada, o comparar tipos incompatibles de forma que un índice conocido no pueda utilizarse eficientemente.
- **Severity:** `MEDIUM` con índice y volumen demostrados; `LOW` como defecto estructural evidente sin impacto medido; de otro modo, pedir contexto.
- **Examples:** `LOWER(email) = ...` sin índice funcional, `YEAR(created_at) = 2026`, `id + 0 = ...`, o conversión implícita del lado de la columna.
- **Recommendation:** transformar el valor, usar un rango equivalente, alinear tipos o crear un índice funcional compatible después de medir.

### PERF-005 - Leading-wildcard search

- **Trigger:** `LIKE '%term'`, `LIKE '%term%'` o equivalente sobre una columna para la que se espera búsqueda indexada convencional.
- **Severity:** `MEDIUM` con tabla grande o plan costoso demostrado; si faltan esos datos, registrar la limitación en `Needs context`.
- **Recommendation:** usar búsqueda de texto, trigramas o un índice especializado compatible con el motor y el patrón funcional.

### PERF-006 - Accidental Cartesian product or incomplete join

- **Trigger:** join implícito por comas sin predicado de correlación, `JOIN` sin condición cuando el dialecto la permite, o una condición que no relaciona los lados y multiplica filas.
- **Severity:** `HIGH` si la multiplicación accidental es evidente; `MEDIUM` si el alcance depende de cardinalidad.
- **Exclude:** `CROSS JOIN` explícito cuyo propósito y tamaño acotado estén declarados.
- **Recommendation:** agregar la relación correcta o expresar `CROSS JOIN` de forma deliberada con límites demostrados.

### PERF-007 - Repeated row-by-row work

- **Trigger:** subconsulta correlacionada, función escalar o acceso repetido por fila cuyo plan o estructura demuestra trabajo redundante significativo.
- **Severity:** `MEDIUM`; elevar a `HIGH` con impacto medido crítico.
- **False-positive guard:** no declarar lenta toda subconsulta correlacionada; algunos motores la transforman. Pedir plan cuando la transformación no sea visible.
- **Recommendation:** evaluar join, preagregación, función de ventana o materialización limitada y comparar planes.

### PERF-008 - Unnecessary sort or duplicate elimination

- **Trigger:** `DISTINCT`, `UNION` o `ORDER BY` costoso que no sea necesario para la intención declarada o que oculte duplicados causados por un join incorrecto.
- **Severity:** `MEDIUM` con costo o error demostrado; `LOW` cuando la redundancia es inequívoca pero el impacto no está medido.
- **Recommendation:** corregir la cardinalidad del join, usar `UNION ALL` solo cuando los duplicados sean aceptables o retirar el orden innecesario.

### PERF-009 - Unstable or deep pagination

- **Trigger:** paginar sin un orden determinista, o usar un `OFFSET` profundo con volumen y latencia relevantes.
- **Severity:** `MEDIUM`; `LOW` para falta de desempate determinista en conjuntos pequeños.
- **Recommendation:** ordenar por una clave única estable y considerar paginación por cursor o clave.

### PERF-010 - Large blocking DML

- **Trigger:** el contexto demuestra que un `UPDATE`, `DELETE`, `INSERT ... SELECT` o cambio de índice afectará muchas filas en una transacción bloqueante.
- **Severity:** `HIGH` con riesgo de bloqueo, log o indisponibilidad; `MEDIUM` cuando el impacto es controlable.
- **False-positive guard:** una sentencia con `WHERE` efectiva no es automáticamente masiva. Exigir volumen, plan o intención.
- **Recommendation:** procesar lotes idempotentes, vigilar locks y log, definir pausa/reintento y validar filas por lote.

## Review constraints

- Reconocer mecanismos equivalentes del dialecto antes de marcar ausencia de límite.
- No prometer que un índice será utilizado ni que hará más rápida la consulta.
- No recomendar `NOLOCK`, hints, desactivar restricciones o retirar ordenamiento sin explicar los cambios de semántica y el dialecto.
- Preferir mediciones comparables y un plan real a consejos genéricos.
- Mantener problemas de corrección producidos por joins o paginación aunque el conjunto de datos de ejemplo sea pequeño.
