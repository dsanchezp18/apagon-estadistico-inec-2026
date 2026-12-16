# Analysis

## Propósito

Un script por gráfico del artículo.

## Contenido

- `01_plot_grafico1_enemdu.R`: indicadores de mercado laboral y pobreza.
- `02_plot_grafico2_convocatorias.R`: convocatorias del INEC (gráfico retirado; archivo histórico).
- `03_plot_grafico3_censos.R`: indicadores de los censos de 2010 y 2022.
- `04_plot_grafico4_cronologia.R`: línea de tiempo de la transición ENEMDU-ENCIET.
- `07_plot_grafico6_enemdu_oct_2026.R`: desempleo, subempleo, empleo adecuado e informalidad, octubre contra mayo de 2026. Pendiente del tabulado del INEC; no está en `MASTER.R` hasta que el archivo esté en `data/raw/`.

## Convención de nombres

`NN_plot_graficoN_tema.R`, en el orden de `MASTER.R`.

## Dependencias

Lee `data/raw/grafico*.csv`, `data/intermediate/enemdu_oct_2026.rds` (gráfico 6) y `code/functions/tema.R`; escribe `outputs/graphs/`.
