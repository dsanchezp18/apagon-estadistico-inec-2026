# ============================================================
# Pobreza y pobreza extrema por semestre, desde 2021
# Author: Daniel Sanchez
# Purpose: Juntar la pobreza y la pobreza extrema por ingresos a nivel
#   nacional, en junio y diciembre de 2021 a junio de 2026, con las cifras
#   oficiales del tabulado de pobreza de junio de 2026 del INEC. Junio de
#   2026 coincide con el cálculo propio de 07_estimate_pobreza_junio.R.
#   Cada semestre lleva su intervalo de confianza al 95 %, y se prueba el
#   cambio de diciembre de 2025 a junio de 2026 con el método del INEC.
# Inputs:  data/raw/202606_Tabulados_Pobreza_EXCEL.xlsx (tabulado del INEC)
# Outputs: data/final/pobreza_semestral.rds (semestres y cambio),
#   outputs/tables/pobreza_semestral.csv (pobreza por semestre),
#   outputs/tables/pobreza_cambio_semestral.csv (prueba del cambio)
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(readxl)
library(stringr)
library(tidyr)

tabulado <- "data/raw/202606_Tabulados_Pobreza_EXCEL.xlsx"

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# La hoja de intervalos de confianza trae, para cada semestre, la
# incidencia nacional y sus límites al 95 %: el mes en la columna B (solo
# en la primera fila de cada bloque), el año en la C, la pobreza en D:F y
# la pobreza extrema en M:O.

intervalos_raw <- read_excel(
  tabulado,
  sheet = "1.3. Intervalos de confianza ",
  range = "B1:O60",
  col_names = FALSE,
  col_types = "text",
  .name_repair = \(x) str_c("col_", seq_along(x))
)

# 2. Prepare data ----

# El año trae notas entre paréntesis, como "2007 (2)". Las filas sin un año
# de cuatro cifras son encabezados y notas al pie, y se van con el filtro.
# Desde 2021 todas las celdas tienen un número.

pobreza_semestral <- intervalos_raw |>
  select(
    mes = col_1,
    anio = col_2,
    Pobreza_incidencia = col_3,
    Pobreza_inferior = col_4,
    Pobreza_superior = col_5,
    `Pobreza extrema_incidencia` = col_12,
    `Pobreza extrema_inferior` = col_13,
    `Pobreza extrema_superior` = col_14
  ) |>
  fill(mes) |>
  mutate(anio = as.integer(str_extract(anio, "^\\d{4}"))) |>
  filter(anio >= 2021) |>
  pivot_longer(
    -c(mes, anio),
    names_to = c("indicador", ".value"),
    names_sep = "_"
  ) |>
  mutate(
    across(c(incidencia, inferior, superior), as.numeric),
    fecha = make_date(anio, if_else(mes == "Junio", 6L, 12L), 1),
    fuente = "Cifra oficial del INEC"
  ) |>
  select(indicador, fecha, incidencia, inferior, superior, fuente) |>
  arrange(indicador, fecha)

# 3. Calculate estimates ----

# Prueba del INEC para el cambio de diciembre de 2025 a junio de 2026: el
# error estándar de cada semestre sale del ancho de su intervalo.

cambio_semestral <- pobreza_semestral |>
  filter(fecha >= as.Date("2025-12-01")) |>
  mutate(se = (superior - inferior) / (2 * 1.96)) |>
  summarise(
    cambio = last(incidencia) - first(incidencia),
    cambio_se = sqrt(sum(se^2)),
    .by = indicador
  ) |>
  mutate(z = cambio / cambio_se, significativo = abs(z) > 1.96)

# 4. Write outputs ----

saveRDS(
  list(semestral = pobreza_semestral, cambio = cambio_semestral),
  "data/final/pobreza_semestral.rds"
)

write_csv(pobreza_semestral, "outputs/tables/pobreza_semestral.csv")

write_csv(cambio_semestral, "outputs/tables/pobreza_cambio_semestral.csv")

message("Pobreza semestral guardada en data/final/ y outputs/tables/")
