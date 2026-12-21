# ============================================================
# Limpieza de los microdatos de personas de la ENEMDU
# Author: Daniel Sanchez
# Purpose: Juntar en una base los microdatos de personas de junio a
#   noviembre de 2025 y de 2026, con las variables del diseño muestral
#   (upm, estrato, fexp), la condición de empleo, el sector del empleo y el
#   ingreso laboral. Solo se guardan las personas con empleo. No se guardan
#   identificadores de vivienda, hogar ni persona.
#   Solo se usan junio a noviembre de 2025 y 2026, para comparar los mismos
#   meses de los dos años.
# Inputs:  data/raw/enemdu_persona_AAAA_MM.csv (17 archivos)
# Outputs: data/intermediate/enemdu_ocupados.rds
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(purrr)
library(readr)
library(stringr)

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

archivos_persona <- list.files(
  "data/raw",
  pattern = "^enemdu_persona_20[0-9]{2}_[0-9]{2}\\.csv$",
  full.names = TRUE
)

# 1. Read inputs ----

# Los CSV de datos abiertos usan punto y coma como separador y coma decimal.
# Todo se lee como texto y se convierte después, porque los códigos llevan
# ceros a la izquierda.

personas_raw <- archivos_persona |>
  map(\(archivo) {
    read_delim(
      archivo,
      delim = ";",
      col_types = cols(.default = col_character()),
      col_select = c(periodo, upm, estrato, fexp, empleo, secemp, ingrl)
    )
  }) |>
  list_rbind()

# 2. Prepare data ----

# empleo = 1 marca a las personas de 15 años y más con empleo. En ingrl, -1
# significa que la persona reportó pérdidas y 999999 que no informó; los dos
# quedan como ingreso faltante. Los trabajadores no remunerados no tienen
# ingreso en la base (vacío), así que las cifras de ingreso son de los
# ocupados con un ingreso reportado: cerca del 89 % cada mes. El servicio
# doméstico y el empleo no clasificado por sector (quien no sabe si su lugar
# de trabajo tiene RUC) se juntan en "Otros": son pocos casos y el no
# clasificado salta mucho.

ocupados <- personas_raw |>
  mutate(
    across(c(fexp, empleo, secemp, ingrl), \(x) {
      parse_number(x, locale = locale(decimal_mark = ","))
    }),
    fecha = ym(periodo),
    anio = year(fecha),
    sector = case_when(
      secemp == 1 ~ "Formal",
      secemp == 2 ~ "Informal",
      secemp %in% c(3, 4) ~ "Otros"
    ),
    ingreso = if_else(ingrl %in% c(-1, 999999), NA_real_, ingrl)
  ) |>
  filter(empleo == 1, year(fecha) >= 2025, month(fecha) >= 6) |>
  select(fecha, anio, upm, estrato, fexp, sector, ingreso)

# 3. Write outputs ----

saveRDS(ocupados, "data/intermediate/enemdu_ocupados.rds")

message("Ocupados de junio a noviembre de 2025 y 2026 en data/intermediate/")
