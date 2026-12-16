# Cleaning

## Propósito

Descarga y limpieza de cada fuente.

## Contenido

- `01_clean_enemdu_empleo_sector.R`: calcula, para cada mes, el cambio del empleo por tipo de empleo frente al mismo mes del año anterior desde el tabulado del INEC y escribe `data/intermediate/enemdu_empleo_sector_creacion.rds`. Lo usa el gráfico 5.

Los gráficos 1 a 4 no tienen scripts de limpieza: los scripts de `code/analysis/`
leen directamente los insumos de `data/raw/`. Ver `documentation/ficha.md`.

Cuando el INEC publique un tabulado nuevo, cópialo a `data/raw/` y cambia `input_path` en el script.
