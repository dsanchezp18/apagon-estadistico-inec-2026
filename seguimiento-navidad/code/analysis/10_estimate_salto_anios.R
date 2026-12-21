# ============================================================
# El cambio de octubre a noviembre en 2021 a 2026
# Author: Daniel Sanchez
# Purpose: Ver si el salto del empleo adecuado de noviembre de 2026 se sale
#   de lo que pasa entre octubre y noviembre en otros años. Para cada año de
#   2021 a 2026 calcula el cambio de la tasa nacional (con su error
#   estándar, con el diseño muestral upm, estrato y fexp) y el cambio de las
#   personas con empleo adecuado por categoría de ocupación y por rama.
# Inputs:  data/intermediate/enemdu_pea.rds
# Outputs: data/final/salto_anios.rds,
#   outputs/tables/salto_anios_tasa.csv,
#   outputs/tables/salto_anios_categoria.csv,
#   outputs/tables/salto_anios_rama.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(srvyr)
library(tidyr)

options(survey.lonely.psu = "adjust")

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)

categorias <- tibble(
  categoria = c(1, 2, 3, 4, 5, 6, 10),
  categoria_nombre = c(
    "Empleado de gobierno", "Empleado privado", "Empleado tercerizado",
    "Jornalero o peón", "Patrono", "Cuenta propia", "Empleado doméstico"
  )
)

ramas <- tibble(
  rama = 1:21,
  rama_nombre = c(
    "Agricultura, ganadería y pesca", "Minas y canteras", "Manufactura",
    "Electricidad y gas", "Agua y saneamiento", "Construcción", "Comercio",
    "Transporte", "Alojamiento y comidas", "Información y comunicación",
    "Finanzas y seguros", "Inmobiliarias", "Actividades profesionales",
    "Servicios administrativos", "Administración pública", "Enseñanza",
    "Salud", "Artes y recreación", "Otros servicios",
    "Hogares empleadores", "Organismos extraterritoriales"
  )
)

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Prepare data ----

octubre_noviembre <- pea |>
  filter(month(fecha) %in% c(10, 11)) |>
  mutate(
    anio = year(fecha),
    mes = if_else(month(fecha) == 10, "octubre", "noviembre"),
    upm_mes = paste(fecha, upm),
    estrato_mes = paste(fecha, estrato)
  )

# 3. Calculate estimates ----

# Tasa de empleo adecuado de octubre y noviembre de cada año. Cada mes es
# una muestra propia: la UPM y el estrato se separan por mes, y el error
# del cambio es la raíz de la suma de las varianzas.

salto_tasa <- octubre_noviembre |>
  as_survey_design(ids = upm_mes, strata = estrato_mes, weights = fexp) |>
  group_by(anio, mes) |>
  summarise(tasa = survey_mean(adecuado)) |>
  ungroup() |>
  as_tibble() |>
  pivot_wider(names_from = mes, values_from = c(tasa, tasa_se)) |>
  transmute(
    anio,
    octubre = 100 * tasa_octubre,
    noviembre = 100 * tasa_noviembre,
    cambio = noviembre - octubre,
    cambio_se = 100 * sqrt(tasa_se_octubre^2 + tasa_se_noviembre^2)
  )

# Personas con empleo adecuado (suma de factores de expansión) por
# categoría de ocupación y por rama, y su cambio de octubre a noviembre.

salto_categoria <- octubre_noviembre |>
  filter(adecuado) |>
  summarise(personas = sum(fexp, na.rm = FALSE), .by = c(anio, mes, categoria)) |>
  pivot_wider(names_from = mes, values_from = personas, values_fill = 0) |>
  mutate(cambio = noviembre - octubre) |>
  inner_join(categorias, by = join_by(categoria))

salto_rama <- octubre_noviembre |>
  filter(adecuado) |>
  summarise(personas = sum(fexp, na.rm = FALSE), .by = c(anio, mes, rama)) |>
  pivot_wider(names_from = mes, values_from = personas, values_fill = 0) |>
  mutate(cambio = noviembre - octubre) |>
  inner_join(ramas, by = join_by(rama))

# 4. Write outputs ----

saveRDS(
  list(
    tasa = salto_tasa,
    categoria = salto_categoria,
    rama = salto_rama
  ),
  "data/final/salto_anios.rds"
)

write_csv(salto_tasa, "outputs/tables/salto_anios_tasa.csv")
write_csv(salto_categoria, "outputs/tables/salto_anios_categoria.csv")
write_csv(salto_rama, "outputs/tables/salto_anios_rama.csv")

message("Cambios de octubre a noviembre en data/final/ y outputs/tables/")
