# Analysis

## Propósito

Un script por gráfico del artículo.

## Contenido

- `01_plot_grafico1_enemdu.R`: indicadores de mercado laboral y pobreza.
- `02_plot_grafico2_convocatorias.R`: convocatorias del INEC (gráfico retirado; archivo histórico).
- `03_plot_grafico3_censos.R`: indicadores de los censos de 2010 y 2022.
- `04_plot_grafico4_cronologia.R`: línea de tiempo de la transición ENEMDU-ENCIET.
- `06_plot_grafico5_empleo_creado.R`: aporte de cada tipo de empleo al crecimiento del empleo entre un mes y el mismo mes del año anterior (ganancias y pérdidas). Para otro periodo, cambia `mes_grafico`.

## Convención de nombres

`NN_plot_graficoN_tema.R`, en el orden de `MASTER.R`.

## Dependencias

Lee `data/raw/grafico*.csv`, `data/intermediate/enemdu_empleo_sector_creacion.rds` (gráfico 5) y `code/functions/tema.R`; escribe `outputs/graphs/`.
