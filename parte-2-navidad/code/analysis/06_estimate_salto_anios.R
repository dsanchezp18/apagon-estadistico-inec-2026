# ============================================================
# El cambio de octubre a noviembre en 2021 a 2026
# Author: Daniel Sanchez
# Purpose: Ver si el salto del empleo adecuado de noviembre de 2026 se sale
#   de lo que pasa entre octubre y noviembre en otros años. Para cada año de
#   2021 a 2026 calcula el cambio de la tasa nacional (con su error
#   estándar, con el diseño muestral upm, estrato y fexp) y el cambio de las
#   personas con empleo adecuado por categoría de ocupación y por rama. El
#   cambio por categoría es el gráfico 3.
# Inputs:  data/intermediate/enemdu_pea.rds (PEA de todos los meses)
# Outputs: data/final/salto_anios.rds (para el gráfico 3),
#   outputs/tables/salto_anios_tasa.csv (tasa nacional),
#   outputs/tables/salto_anios_categoria.csv (por categoría),
#   outputs/tables/salto_anios_rama.csv (por rama),
#   outputs/tables/salto_anios_afiliacion.csv (por afiliación al IESS)
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(srvyr)
library(tidyr)

# Una UPM sola en su estrato aporta varianza cero en vez de romper el
# cálculo.

options(survey.lonely.psu = "adjust")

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

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Prepare data ----

# Cada mes es una muestra propia: la UPM y el estrato se separan por mes.

octubre_noviembre <- pea |>
  filter(month(fecha) %in% c(10, 11)) |>
  mutate(
    anio = year(fecha),
    mes = if_else(month(fecha) == 10, "octubre", "noviembre"),
    upm_mes = paste(fecha, upm),
    estrato_mes = paste(fecha, estrato)
  )

# 3. Calculate estimates ----

# Tasa de empleo adecuado de octubre y noviembre de cada año. El error del
# cambio es la raíz de la suma de las varianzas de los dos meses.

salto_tasa <- octubre_noviembre |>
  as_survey_design(ids = upm_mes, strata = estrato_mes, weights = fexp) |>
  group_by(anio, mes) |>
  summarise(tasa = survey_mean(adecuado, vartype = "se")) |>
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
  summarise(
    personas = sum(fexp, na.rm = FALSE),
    .by = c(anio, mes, categoria)
  ) |>
  pivot_wider(names_from = mes, values_from = personas, values_fill = 0) |>
  mutate(cambio = noviembre - octubre) |>
  inner_join(categorias, by = join_by(categoria))

salto_rama <- octubre_noviembre |>
  filter(adecuado) |>
  summarise(
    personas = sum(fexp, na.rm = FALSE),
    .by = c(anio, mes, rama)
  ) |>
  pivot_wider(names_from = mes, values_from = personas, values_fill = 0) |>
  mutate(cambio = noviembre - octubre) |>
  inner_join(ramas, by = join_by(rama))

# Ocupados y personas con empleo adecuado según su afiliación al IESS, con
# el error estándar de cada total. El error del cambio es la raíz de la suma
# de las varianzas de los dos meses.

salto_afiliacion <- octubre_noviembre |>
  filter(condact %in% 1:6) |>
  as_survey_design(ids = upm_mes, strata = estrato_mes, weights = fexp) |>
  group_by(anio, mes, afiliacion) |>
  summarise(
    ocupados = survey_total(vartype = "se"),
    adecuados = survey_total(adecuado, vartype = "se")
  ) |>
  ungroup() |>
  as_tibble() |>
  pivot_wider(
    names_from = mes,
    values_from = c(ocupados, ocupados_se, adecuados, adecuados_se)
  ) |>
  transmute(
    anio,
    afiliacion,
    ocupados_cambio = ocupados_noviembre - ocupados_octubre,
    adecuados_octubre,
    adecuados_noviembre,
    adecuados_cambio = adecuados_noviembre - adecuados_octubre,
    adecuados_cambio_se = sqrt(
      adecuados_se_octubre^2 + adecuados_se_noviembre^2
    )
  )

# 4. Write outputs ----

saveRDS(
  list(
    tasa = salto_tasa,
    categoria = salto_categoria,
    rama = salto_rama,
    afiliacion = salto_afiliacion
  ),
  "data/final/salto_anios.rds"
)

write_csv(salto_tasa, "outputs/tables/salto_anios_tasa.csv")
write_csv(salto_categoria, "outputs/tables/salto_anios_categoria.csv")
write_csv(salto_rama, "outputs/tables/salto_anios_rama.csv")
write_csv(salto_afiliacion, "outputs/tables/salto_anios_afiliacion.csv")

message("Cambios de octubre a noviembre en data/final/ y outputs/tables/")
