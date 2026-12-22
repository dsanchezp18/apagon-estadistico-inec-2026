# Parte 2. Navidad con datos

Seguimiento al artículo [Apagón estadístico: ¿qué está pasando en el INEC en 2026?](../parte-1-apagon/), con las cifras de empleo de junio a noviembre de 2026 que el INEC publicó el 20 de diciembre de 2026. El texto está en `article/index.Rmd`.

## Cómo reproducir

Desde esta carpeta (`parte-2-navidad/`):

```text
Rscript MASTER.R
```

`MASTER.R` descarga del INEC los tabulados de mercado laboral y de pobreza y los microdatos de personas de la ENEMDU, los limpia, hace las estimaciones y guarda los gráficos. Usa el tema común de `../code/functions/tema.R`.

## Código

Los scripts corren en el orden de su número. Los de `estimate` calculan y guardan tablas y bases; los de `plot` solo dibujan.

| Script | Qué hace |
|---|---|
| `code/cleaning/00_download_inec.R` | Descarga tabulados y microdatos |
| `code/cleaning/01_clean_enemdu_tabulados.R` | Tasas, poblaciones y empleo por sector del tabulado |
| `code/cleaning/02_clean_enemdu_microdatos.R` | Ocupados con ingreso y variables del diseño muestral |
| `code/cleaning/03_clean_enemdu_pea.R` | PEA con condición de actividad, categoría, rama, provincia y ciudad |
| `code/analysis/01_estimate_intervalos_2026.R` | Intervalos de confianza de las tasas de 2026 |
| `code/analysis/02_estimate_ingresos.R` | Mediana del ingreso y ocupados bajo el salario básico |
| `code/analysis/03_estimate_salto_noviembre.R` | Tabla 1 (descomposición del salto) y tramos de ingreso |
| `code/analysis/04_estimate_salto_detalle.R` | Detalle del salto: categoría, rama, horas, pesos provinciales fijos, errores y trimestres móviles |
| `code/analysis/05_estimate_errores_inec.R` | Reproduce las pruebas de significancia de los boletines del INEC |
| `code/analysis/06_estimate_salto_anios.R` | Cambio de octubre a noviembre de 2021 a 2026 |
| `code/analysis/07_estimate_pobreza_junio.R` | Pobreza de junio de 2025 y 2026 con los microdatos |
| `code/analysis/08_estimate_pobreza_semestral.R` | Serie semestral de pobreza desde 2021 |
| `code/analysis/09_estimate_provincias.R` | Empleo adecuado y desempleo por provincia |
| `code/analysis/10_estimate_ciudades.R` | Empleo adecuado e ingreso en las cinco ciudades grandes |
| `code/analysis/11` a `16_plot_grafico*.R` | Gráficos 1 a 6 del artículo |
| `code/analysis/17` a `22_plot_recorte_*.R` | Gráficos que salieron del texto y quedan para otro artículo (ver `article/recortes.md`) |

## Carpetas

| Carpeta | Qué guarda |
|---|---|
| `data/raw/` | Tabulados del INEC (versionados) y CSV de microdatos (no versionados: pesan unos 130 MB y `00_download_inec.R` los vuelve a bajar) |
| `data/intermediate/`, `data/final/` | Bases `.rds` que produce el pipeline (no versionadas) |
| `outputs/graphs/` | `grafico1` a `grafico6` (los del artículo) y `recorte_*`, en `.png` y `.svg` |
| `outputs/tables/` | Cifras en CSV y registro de la sesión de R |
| `outputs/pdf/` | PDF del artículo |
| `article/` | Texto (`index.Rmd` y su render `index.md`), imágenes y recortes |
| `documentation/` | Ficha de datos y métodos |
| `nota-de-prensa/` | Nota de prensa del 21 de diciembre de 2026 (texto y PDF), que cubre los artículos de octubre y diciembre |

## Dependencias

R con `dplyr`, `ggplot2`, `lubridate`, `purrr`, `readr`, `readxl`, `scales`, `srvyr`, `stringr`, `tidyr`, `ragg` y `svglite`.
