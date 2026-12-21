# ============================================================
# Pobreza por ingresos de junio de 2025 y junio de 2026
# Author: Daniel Sanchez
# Purpose: Calcular la pobreza y la pobreza extrema por ingresos con los
#   microdatos de la ENEMDU de junio, que el INEC usa para la cifra del
#   primer semestre. Las bases ya traen, para cada persona, las marcas de
#   pobreza (pobreza, epobreza) que pone el INEC con su línea del mes. El
#   diseño es el de la tabla 7 del documento de diseño muestral: ids = upm,
#   strata = estrato, weights = fexp. Cada junio es una muestra distinta,
#   así que el error de la diferencia es la raíz de la suma de las
#   varianzas.
# Inputs:  data/raw/enemdu_persona_2025_06.csv (junio de 2025),
#   data/raw/enemdu_persona_2026_06.csv (junio de 2026)
# Outputs: data/final/pobreza_junio.rds, outputs/tables/pobreza_junio.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(purrr)
library(readr)
library(srvyr)
library(tidyr)

archivos <- c(
  "2025" = "data/raw/enemdu_persona_2025_06.csv",
  "2026" = "data/raw/enemdu_persona_2026_06.csv"
)

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# Los CSV del INEC usan punto y coma y coma decimal. Todo se lee como texto
# y el factor de expansión se convierte después. Las marcas de pobreza
# vienen en blanco para las personas sin ingreso per cápita calculado.

personas_raw <- archivos |>
  map(\(archivo) {
    read_delim(
      archivo,
      delim = ";",
      locale = locale(decimal_mark = ","),
      col_select = c(area, pobreza, epobreza, fexp, upm, estrato),
      col_types = cols(.default = col_character()),
      show_col_types = FALSE
    )
  }) |>
  list_rbind(names_to = "anio")

# 2. Prepare data ----

# Se dejan fuera las personas sin marca de pobreza (239 en 2025 y 172 en
# 2026), igual que en el cálculo del INEC. Cada junio es una muestra
# propia, así que la UPM y el estrato se separan por año.

personas <- personas_raw |>
  filter(pobreza %in% c("0", "1")) |>
  mutate(
    pobre = as.numeric(pobreza == "1"),
    pobre_extremo = as.numeric(epobreza == "1"),
    area = if_else(area == "1", "Urbana", "Rural"),
    fexp = parse_number(fexp, locale = locale(decimal_mark = ",")),
    upm_anio = paste(anio, upm),
    estrato_anio = paste(anio, estrato)
  )

diseno <- personas |>
  as_survey_design(
    ids = upm_anio,
    strata = estrato_anio,
    weights = fexp,
    nest = TRUE
  )

# 3. Calculate estimates ----

# La misma estimación a nivel nacional y por área, en porcentaje.

nacional <- diseno |>
  group_by(anio) |>
  summarise(
    pobreza = survey_mean(pobre, vartype = "se"),
    extrema = survey_mean(pobre_extremo, vartype = "se")
  ) |>
  mutate(area = "Nacional")

por_area <- diseno |>
  group_by(anio, area) |>
  summarise(
    pobreza = survey_mean(pobre, vartype = "se"),
    extrema = survey_mean(pobre_extremo, vartype = "se")
  )

pobreza_junio <- bind_rows(nacional, por_area) |>
  mutate(across(starts_with(c("pobreza", "extrema")), \(x) 100 * x))

# Cambio de junio de 2025 a junio de 2026, con su error estándar.

cambio <- pobreza_junio |>
  pivot_wider(
    id_cols = area,
    names_from = anio,
    values_from = c(pobreza, pobreza_se, extrema, extrema_se)
  ) |>
  mutate(
    cambio_pobreza = pobreza_2026 - pobreza_2025,
    cambio_pobreza_se = sqrt(pobreza_se_2025^2 + pobreza_se_2026^2),
    cambio_extrema = extrema_2026 - extrema_2025,
    cambio_extrema_se = sqrt(extrema_se_2025^2 + extrema_se_2026^2)
  )

# 4. Write outputs ----

saveRDS(
  list(niveles = pobreza_junio, cambio = cambio),
  "data/final/pobreza_junio.rds"
)

write_csv(cambio, "outputs/tables/pobreza_junio.csv")

message("Pobreza de junio en data/final/ y outputs/tables/")
