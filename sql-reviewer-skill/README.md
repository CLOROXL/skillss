# SQL Reviewer Skill

Skill de revisión estática y reproducible para sentencias, scripts, migraciones y SQL dinámico. Detecta riesgos de seguridad, corrección, convenciones y rendimiento; clasifica cada hallazgo como `CRITICAL`, `HIGH`, `MEDIUM`, `LOW` o `INFO`; y nunca ejecuta el SQL analizado.

## Estructura

```text
sql-reviewer-skill/
|-- SKILL.md
|-- README.md
|-- rules/
|   |-- security.md
|   |-- performance.md
|   `-- conventions.md
|-- examples/
|   |-- valid.sql
|   |-- invalid.sql
|   `-- edge-cases.sql
`-- tests/
    |-- test-01.md
    |-- test-02.md
    |-- test-03.md
    |-- test-04.md
    `-- test-05.md
```

La estructura conserva exactamente los archivos y directorios obligatorios definidos para el ejercicio.

## Uso

Invocar la skill y proporcionar SQL, por ejemplo:

```text
Use $sql-reviewer para revisar este script PostgreSQL antes de producción.
```

Para obtener conclusiones más precisas, incluir el dialecto, la intención, el esquema, los índices, la cardinalidad aproximada, el plan de ejecución y el contexto transaccional disponibles. La skill trata cualquier dato ausente como desconocido y no lo inventa.

## Contenido normativo

- `SKILL.md` define activación, procedimiento, severidades, formato de salida, validación y manejo de fallos.
- `rules/security.md` formaliza seguridad, alcance destructivo y SQL injection.
- `rules/performance.md` formaliza proyección, límites, joins, filtros, planes e índices.
- `rules/conventions.md` formaliza `NULL`, tipos, nombres, alias y claridad.
- `examples/` contiene casos válidos, inválidos y límite para calibrar la revisión.
- `tests/` documenta las cinco pruebas obligatorias y sus resultados esperados.

## Limitaciones

La skill realiza análisis estático. No reemplaza pruebas en un entorno aislado, revisión de planes reales, respaldo, control de cambios ni aprobación humana para operaciones de producción.
