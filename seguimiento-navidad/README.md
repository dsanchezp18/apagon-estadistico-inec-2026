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
| `code/cleaning/` | `00_download_inec.R` (descarga), `01_clean_enemdu_tabulados.R` (tasas y empleo por sector), `02_clean_enemdu_microdatos.R` (ocupados con ingreso y diseño muestral), `03_clean_enemdu_pea.R` (PEA con condición de actividad, categoría, rama y provincia) |
| `code/analysis/` | Intervalos de confianza de 2026 (`00_estimate_intervalos_2026.R`), gráfico 1 (desempleo), gráfico 2 (empleo por sector), estimación de ingresos con `srvyr` , gráfico 3 (ocupados bajo el SBU), descomposición del salto de noviembre, gráfico 4 (ocupados por tramo de ingreso), gráfico 5 (empleo adecuado de 2026 frente a 2021 a 2025) y detalle del salto de noviembre (`08_estimate_salto_detalle.R`: categoría, rama, pesos provinciales fijos, errores estándar y trimestres móviles), reproducción de las pruebas de significancia del boletín del INEC (`09_estimate_errores_inec.R`), cambio de octubre a noviembre de 2021 a 2026 (`10_estimate_salto_anios.R`) gráficos 6 y 7 (ese cambio por categoría de ocupación y por rama) y gráfico 8 (aporte de cada sector al crecimiento del empleo, diciembre de 2008 a 2025 y noviembre de 2026, a partir del boceto de Amanda Palma) y pobreza por ingresos de junio de 2025 y 2026 (`13_estimate_pobreza_junio.R`), y empleo adecuado y desempleo por provincia de junio a octubre, con el gráfico 9 (`14_estimate_provincias.R`) |
| `data/raw/` | El tabulado de noviembre de 2026 (versionado) y los CSV de microdatos (no versionados: pesan unos 130 MB y `00_download_inec.R` los vuelve a bajar) |
| `data/intermediate/`, `data/final/` | Bases `.rds` que produce el pipeline (no versionadas) |
| `outputs/graphs/` | `grafico1` a `grafico5`, en `.png` y `.svg` |
| `outputs/tables/` | Cifras en CSV y registro de la sesión de R |
| `article/` | Borrador del artículo (`index.md`), bibliografía e imágenes |
| `documentation/` | Ficha de datos y métodos |

## Dependencias

R con `dplyr`, `ggplot2`, `lubridate`, `purrr`, `readr`, `readxl`, `scales`, `srvyr`, `stringr`, `tidyr`, `ragg` y `svglite`.
