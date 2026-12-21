# ============================================================
# Limpieza de la PEA de los microdatos de la ENEMDU
# Author: Daniel Sanchez
# Purpose: Juntar en una base a las personas de la población económicamente
#   activa (PEA) de todos los meses bajados, con el diseño muestral (upm,
#   estrato, fexp), la condición de actividad, el sexo, la categoría de
#   ocupación, la afiliación al IESS, la rama de actividad, la provincia,
#   la ciudad, las horas trabajadas y el ingreso laboral. De esta base salen
#   los intervalos de 2026, el detalle del salto del empleo adecuado de
#   noviembre de 2026 (gráficos 3 y 4), las provincias y las ciudades
#   (gráfico 6). No se guardan identificadores de vivienda, hogar ni persona.
# Inputs:  data/raw/enemdu_persona_AAAA_MM.csv (29 archivos)
# Outputs: data/intermediate/enemdu_pea.rds (PEA de todos los meses)
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(purrr)
library(readr)
library(stringr)

archivos_persona <- list.files(
  "data/raw",
  pattern = "^enemdu_persona_20[0-9]{2}_[0-9]{2}\\.csv$",
  full.names = TRUE
)

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# Separador punto y coma y coma decimal. Todo se lee como texto porque los
# códigos llevan ceros a la izquierda.

personas_raw <- archivos_persona |>
  map(\(archivo) {
    read_delim(
      archivo,
      delim = ";",
      col_types = cols(.default = col_character()),
      col_select = c(
        periodo, ciudad, upm, estrato, fexp, condact, p02, p05a, p05b, p42,
        rama1, p51a, ingrl
      )
    )
  }) |>
  list_rbind()

# 2. Prepare data ----

# condact va de 1 (empleo adecuado) a 8 (desempleo oculto) en la PEA; 0 son
# los menores de 15 años y 9 la población inactiva. El código de ciudad
# perdió el cero inicial en algunas provincias: de sus seis dígitos, los dos
# primeros son la provincia. p02 es el sexo (1 hombre, 2 mujer), p42 la
# categoría de ocupación, rama1 la rama y p51a las horas trabajadas la
# semana pasada en el trabajo principal. En ingrl, -1 (pérdidas) y 999999
# (no informó) quedan como ingreso faltante. p05a y p05b son los dos seguros
# que la persona dice tener (pregunta 5, "está afiliado o cubierto por"):
# 1 IESS seguro general, 2 IESS seguro voluntario, 3 seguro campesino.

pea <- personas_raw |>
  mutate(
    across(c(fexp, condact, p02, p05a, p05b, p42, rama1, p51a, ingrl), \(x) {
      parse_number(x, locale = locale(decimal_mark = ","))
    }),
    fecha = ym(periodo),
    ciudad = str_pad(ciudad, 6, side = "left", pad = "0"),
    provincia = str_sub(ciudad, 1, 2),
    ingreso = if_else(ingrl %in% c(-1, 999999), NA_real_, ingrl),
    adecuado = condact == 1,
    afiliacion = case_when(
      p05a %in% 1:2 | p05b %in% 1:2 ~ "IESS general o voluntario",
      p05a == 3 | p05b == 3 ~ "Seguro campesino",
      .default = "Sin IESS"
    )
  ) |>
  filter(condact %in% 1:8) |>
  select(
    fecha, upm, estrato, fexp, provincia, ciudad, condact, adecuado,
    sexo = p02, categoria = p42, afiliacion, rama = rama1, horas = p51a,
    ingreso
  )

# 3. Write outputs ----

saveRDS(pea, "data/intermediate/enemdu_pea.rds")

message("PEA guardada en data/intermediate/")
