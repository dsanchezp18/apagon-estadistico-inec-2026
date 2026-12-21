# ============================================================
# Limpieza de la PEA de los microdatos de la ENEMDU
# Author: Daniel Sanchez
# Purpose: Juntar en una base a las personas de la población económicamente
#   activa (PEA) de todos los meses bajados, con el diseño muestral (upm,
#   estrato, fexp), la condición de actividad, el sexo, la categoría de
#   ocupación, la rama de actividad, la provincia
#   y las horas trabajadas. Sirve para ver dónde aparece el salto del empleo
#   adecuado de noviembre de 2026 y para los intervalos de confianza de
#   2026. No se guardan identificadores de vivienda, hogar ni persona.
# Inputs:  data/raw/enemdu_persona_AAAA_MM.csv (17 archivos)
# Outputs: data/intermediate/enemdu_pea.rds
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
        periodo, ciudad, upm, estrato, fexp, condact, p02, p42, rama1,
        p51a
      )
    )
  }) |>
  list_rbind()

# 2. Prepare data ----

# condact va de 1 (empleo adecuado) a 8 (desempleo oculto) en la PEA; 0 son
# los menores de 15 años y 9 la población inactiva. El código de ciudad
# perdió el cero inicial en algunas provincias: los dos primeros dígitos de
# los seis son la provincia. p02 es el sexo (1 hombre, 2 mujer). p51a son
# las horas trabajadas la semana pasada
# en el trabajo principal.

pea <- personas_raw |>
  mutate(
    across(c(fexp, condact, p02, p42, rama1, p51a), \(x) {
      parse_number(x, locale = locale(decimal_mark = ","))
    }),
    fecha = ym(periodo),
    provincia = str_sub(str_pad(ciudad, 6, side = "left", pad = "0"), 1, 2),
    adecuado = condact == 1
  ) |>
  filter(condact %in% 1:8) |>
  select(
    fecha, upm, estrato, fexp, provincia, condact, adecuado,
    sexo = p02, categoria = p42, rama = rama1, horas = p51a
  )

# 3. Write outputs ----

saveRDS(pea, "data/intermediate/enemdu_pea.rds")

message("PEA guardada en data/intermediate/")
