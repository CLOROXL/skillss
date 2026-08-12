# Convention and correctness rules

Aplicar estas reglas a semántica de `NULL`, tipos, nombres y claridad. No convertir preferencias de estilo en fallos de producción.

## Rule catalog

### CONV-001 - Invalid NULL comparison

- **Trigger:** comparar con `NULL` mediante `=`, `<>`, `!=` u otro operador ordinario cuando se pretende comprobar ausencia o presencia.
- **Severity:** `HIGH` porque el resultado entra en lógica de tres valores y normalmente no coincide con la intención.
- **Exclude:** `IS NULL`, `IS NOT NULL`, `IS DISTINCT FROM`, `IS NOT DISTINCT FROM` y construcciones válidas del dialecto.
- **Recommendation:** usar el predicado nulo correspondiente y conservar la intención declarada.

### CONV-002 - Nullable NOT IN

- **Trigger:** usar `NOT IN` cuando la lista contiene `NULL` o cuando el esquema suministrado demuestra que la subconsulta puede devolver `NULL`.
- **Severity:** `HIGH` cuando la nulabilidad o un `NULL` literal están demostrados; usar `Needs context` cuando solo sean posibles.
- **Insufficient context:** si la nulabilidad es desconocida, pedir la restricción; no afirmar el defecto.
- **Recommendation:** usar `NOT EXISTS` con correlación correcta o filtrar `NULL` de forma explícita si esa semántica es la deseada.

### CONV-003 - Outer join null rejection

- **Trigger:** filtrar en `WHERE` una columna del lado anulable de un `LEFT`, `RIGHT` o `FULL JOIN` y la intención suministrada exige conservar filas sin coincidencia.
- **Severity:** `MEDIUM`.
- **Insufficient context:** si la intención no está declarada, explicar ambas interpretaciones en `Needs context`.
- **Recommendation:** mover la condición a `ON` para conservar filas no coincidentes, o cambiar a `INNER JOIN` para expresar la exclusión deliberada.

### CONV-004 - Unsuitable data type

Marcar solo con DDL, esquema o rangos suficientes:

| Condición confirmada | Severidad base | Recomendación |
| --- | --- | --- |
| `FLOAT` o `REAL` para importes que requieren exactitud decimal | `MEDIUM` | Usar `DECIMAL` o `NUMERIC` con precisión y escala justificadas. |
| Entero incapaz de representar el rango suministrado | `MEDIUM` | Elegir el entero mínimo que cubra el rango y crecimiento. |
| Fecha/hora sin zona para instantes entre zonas | `MEDIUM` | Definir semántica UTC/zona y usar el tipo compatible del motor. |
| `CHAR` para valores realmente variables con efectos de relleno | `LOW` | Usar un tipo variable apropiado si conserva la semántica. |
| Tipo de texto sin límite donde el dialecto o índice exige uno | `LOW` o `MEDIUM` según impacto | Definir un límite basado en dominio, no uno arbitrario. |

No marcar un tipo solo por preferencia. No inventar máximos, precisión, codificación ni zona horaria.

### CONV-005 - Weak or misleading names

- **Trigger:** nombres placeholder inequívocos como `value1`, `thing`, `table1`, `column1` o `tmp1` en objetos persistentes; nombres engañosos demostrados por su uso; o incumplimiento objetivo de una convención proporcionada por el proyecto. Tratar palabras reservadas dependientes del dialecto mediante `CONV-009`.
- **Severity:** `LOW`; elevar a `MEDIUM` solo si el nombre provoca una ambigüedad funcional demostrada.
- **False-positive guards:** aceptar alias cortos y convencionales en una consulta pequeña cuando su significado sea claro. No exigir una preferencia personal de mayúsculas o `snake_case`.
- **Recommendation:** usar nombres de dominio consistentes y, para palabras reservadas heredadas, planear una migración en vez de depender de quoting adicional.

### CONV-006 - INSERT without target columns

- **Trigger:** `INSERT INTO table VALUES (...)` sin una lista explícita de columnas en código persistente o migraciones de larga vida.
- **Severity:** `MEDIUM` cuando cambios de esquema pueden reasignar valores; `LOW` en un fixture aislado y controlado.
- **Recommendation:** enumerar columnas en el orden correspondiente.

### CONV-007 - Ambiguous or misleading qualification

- **Trigger:** una referencia de columna es ambigua entre varias fuentes, un alias oculta el origen o se reutiliza de forma contradictoria.
- **Severity:** `MEDIUM` si produce error o selecciona una columna equivocada; `LOW` si solo reduce claridad.
- **Recommendation:** calificar las columnas relevantes y usar alias breves pero semánticos.

### CONV-008 - Fragile temporal boundary

- **Trigger:** usar un límite inclusivo que omite fracciones o duplica el borde de un periodo, por ejemplo una fecha final con `23:59:59`, cuando el tipo suministrado posee mayor precisión.
- **Severity:** `MEDIUM` con intención de periodo demostrada.
- **Recommendation:** usar un intervalo semiabierto: `timestamp >= start AND timestamp < next_boundary`.

### CONV-009 - Dialect or portability mismatch

- **Trigger:** usar sintaxis o tipos incompatibles con el motor y versión declarados, o mezclar dialectos dentro del mismo script sin separación.
- **Severity:** `MEDIUM` si impide ejecutar; `LOW` si solo limita portabilidad requerida.
- **False-positive guard:** con dialecto desconocido, no crear el hallazgo; pedir motor y versión.
- **Recommendation:** proponer únicamente sintaxis confirmada para el dialecto declarado.

### CONV-010 - Unclear statement contract

- **Trigger:** una consulta compartida depende del orden implícito, devuelve columnas duplicadas sin alias, o usa `SELECT *` en una interfaz cuyo contrato declarado debe ser estable.
- **Severity:** `LOW`, o `MEDIUM` si el contrato roto está demostrado.
- **Recommendation:** declarar orden cuando sea funcional, usar alias de salida únicos y enumerar columnas.

### CONV-011 - Unstable row cap

- **Trigger:** usar `LIMIT`, `TOP`, `FETCH` o equivalente sin `ORDER BY` cuando determina filas a modificar, una página o un resultado persistido.
- **Severity:** `MEDIUM`; usar `LOW` para una muestra ad hoc cuyo carácter no determinista sea aceptable.
- **Insufficient context:** no inventar una clave de orden. Pedir una clave única y estable.
- **Recommendation:** ordenar por el criterio funcional y un desempate único.

### CONV-012 - Fragile natural join

- **Trigger:** usar `NATURAL JOIN`, cuya condición puede cambiar silenciosamente al agregar columnas con el mismo nombre.
- **Severity:** `MEDIUM`.
- **Recommendation:** reemplazarlo por `JOIN ... ON` o `USING (...)` solo cuando el esquema suministrado permita identificar las columnas correctas.

## Review constraints

- Separar corrección de estilo. Informar una preferencia de formato, capitalización o comas solo si el usuario solicita explícitamente una guía de estilo.
- No reescribir `NULL` con valores centinela sin requisitos de dominio.
- No cambiar outer joins, tipos o límites temporales sin declarar el cambio de semántica.
- Citar el motor y versión cuando la recomendación dependa del dialecto.
