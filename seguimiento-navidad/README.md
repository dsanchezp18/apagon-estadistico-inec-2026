# Navidad con datos: seguimiento al apagón estadístico

Seguimiento al artículo [Apagón estadístico: ¿qué está pasando en el INEC en 2026?](../article/index.md), con las cifras de empleo de junio a noviembre de 2026 que el INEC publicó el 20 de diciembre de 2026.

## Cómo reproducir

Desde esta carpeta (`seguimiento-navidad/`):

```r
source("MASTER.R")
```

`MASTER.R` descarga del INEC el tabulado de mercado laboral de noviembre de 2026 y los microdatos de personas de junio a noviembre de 2025 y 2026, limpia los datos, estima los ingresos, separa el salto del empleo adecuado de noviembre en numerador y denominador, y guarda los cuatro gráficos. Usa el tema de gráficos del artículo original (`../code/functions/tema.R`).

## Contenido

| Carpeta | Qué guarda |
|---|---|
| `code/cleaning/` | `00_download_inec.R` (descarga), `01_clean_enemdu_tabulados.R` (tasas y empleo por sector), `02_clean_enemdu_microdatos.R` (ocupados con ingreso y diseño muestral) |
| `code/analysis/` | Gráfico 1 (desempleo y empleo adecuado), gráfico 2 (empleo por sector), estimación de ingresos con `srvyr` , gráfico 3 (ocupados bajo el SBU), descomposición del salto de noviembre y gráfico 4 (ocupados por tramo de ingreso) |
| `data/raw/` | El tabulado de noviembre de 2026 (versionado) y los CSV de microdatos (no versionados: pesan unos 130 MB y `00_download_inec.R` los vuelve a bajar) |
| `data/intermediate/`, `data/final/` | Bases `.rds` que produce el pipeline (no versionadas) |
| `outputs/graphs/` | `grafico1` a `grafico4`, en `.png` y `.svg` |
| `outputs/tables/` | Cifras en CSV y registro de la sesión de R |
| `article/` | Borrador del artículo (`index.md`), bibliografía e imágenes |
| `documentation/` | Ficha de datos y métodos |

## Dependencias

R con `dplyr`, `ggplot2`, `lubridate`, `purrr`, `readr`, `readxl`, `scales`, `srvyr`, `stringr`, `tidyr`, `ragg` y `svglite`.
