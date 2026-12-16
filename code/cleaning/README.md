# Cleaning

## Propósito

Descarga y limpieza de cada fuente.

## Contenido

- `02_clean_enemdu_oct_2026.R`: extrae del tabulado de la ENEMDU de junio a octubre de 2026 los cuatro indicadores de mayo y octubre y escribe `data/intermediate/enemdu_oct_2026.rds`. Lo usa el gráfico 6. Cambia `input_path`, `periodo_base` y `periodo_nuevo` si el archivo o el periodo difieren.

Los gráficos 1 a 4 no tienen scripts de limpieza: los scripts de `code/analysis/`
leen directamente los insumos de `data/raw/`. Ver `documentation/ficha.md`.
