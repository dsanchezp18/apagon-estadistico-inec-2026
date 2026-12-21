# ============================================================
# Dónde aparece el salto del empleo adecuado de noviembre de 2026
# Author: Daniel Sanchez
# Purpose: Contar a las personas con empleo adecuado por categoría de
#   ocupación y por rama en octubre y noviembre de 2026; recalcular la tasa
#   nacional de cada mes con el peso de cada provincia fijo; estimar el error
#   estándar de la tasa con el diseño muestral (upm, estrato, fexp); y
#   calcular la tasa por trimestre móvil, que es como el documento de diseño
#   muestral del INEC propone leer las cifras mensuales.
# Inputs:  data/intermediate/enemdu_pea.rds
# Outputs: outputs/tables/salto_por_categoria.csv,
#   outputs/tables/salto_por_rama.csv,
#   outputs/tables/salto_por_condicion.csv,
#   outputs/tables/salto_pruebas.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(purrr)
library(readr)
library(srvyr)
library(tidyr)

options(survey.lonely.psu = "adjust")

mes_antes <- ymd("2026-10-01")
mes_salto <- ymd("2026-11-01")
mes_anio_antes <- ymd("2025-11-01")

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

# 2. Count adequate employment by category and industry ----

salto_categoria <- pea |>
  filter(fecha %in% c(mes_antes, mes_salto), adecuado) |>
  summarise(personas = sum(fexp, na.rm = FALSE), .by = c(fecha, categoria)) |>
  pivot_wider(names_from = fecha, values_from = personas, values_fill = 0) |>
  rename(octubre = 2, noviembre = 3) |>
  mutate(cambio = noviembre - octubre) |>
  inner_join(categorias, by = join_by(categoria)) |>
  arrange(desc(cambio))

# Por rama se cuenta también a todos los ocupados (condact 1 a 6), para ver
# si el empleo adecuado sube en ramas donde el empleo total no sube.

salto_rama <- pea |>
  filter(fecha %in% c(mes_antes, mes_salto), condact %in% 1:6) |>
  summarise(
    adecuado = sum(fexp * adecuado, na.rm = FALSE),
    ocupados = sum(fexp, na.rm = FALSE),
    .by = c(fecha, rama)
  ) |>
  pivot_wider(
    names_from = fecha,
    values_from = c(adecuado, ocupados),
    values_fill = 0
  ) |>
  rename(
    adecuado_octubre = 2, adecuado_noviembre = 3,
    ocupados_octubre = 4, ocupados_noviembre = 5
  ) |>
  mutate(
    cambio_adecuado = adecuado_noviembre - adecuado_octubre,
    cambio_ocupados = ocupados_noviembre - ocupados_octubre
  ) |>
  inner_join(ramas, by = join_by(rama)) |>
  arrange(desc(cambio_adecuado))

# Por condición de actividad (la fila 99 es la parte de los ocupados con
# jornada completa, en %), para ver de qué grupos salen las personas con
# empleo adecuado, y la parte de los ocupados que trabajó 40 horas o más.
# Quien no reporta horas cuenta como menos de 40.

salto_condicion <- pea |>
  filter(fecha %in% c(mes_antes, mes_salto)) |>
  summarise(personas = sum(fexp, na.rm = FALSE), .by = c(fecha, condact)) |>
  pivot_wider(names_from = fecha, values_from = personas, values_fill = 0) |>
  rename(octubre = 2, noviembre = 3) |>
  mutate(cambio = noviembre - octubre) |>
  arrange(condact)

horas_40 <- pea |>
  filter(fecha %in% c(mes_antes, mes_salto), condact %in% 1:6) |>
  summarise(
    jornada_completa = 100 * sum(fexp[horas >= 40], na.rm = TRUE) /
      sum(fexp, na.rm = FALSE),
    .by = fecha
  )

# 3. Recalculate the rate with fixed province weights ----

# La ENEMDU mensual solo es representativa a nivel nacional y por área, así
# que el peso de cada provincia en la PEA cambia mucho de un mes a otro. Si
# el salto viniera de esos cambios, desaparecería al dar a cada provincia
# su peso promedio de los doce meses.

tasa_provincia <- pea |>
  filter(year(fecha) >= 2025, month(fecha) >= 6) |>
  summarise(
    pea = sum(fexp, na.rm = FALSE),
    adecuado = sum(fexp * adecuado, na.rm = FALSE),
    .by = c(fecha, provincia)
  ) |>
  mutate(tasa = adecuado / pea)

peso_fijo <- tasa_provincia |>
  summarise(pea_promedio = mean(pea, na.rm = FALSE), .by = provincia) |>
  mutate(peso = pea_promedio / sum(pea_promedio, na.rm = FALSE))

tasa_peso_fijo <- tasa_provincia |>
  left_join(peso_fijo, by = join_by(provincia)) |>
  summarise(
    tasa_oficial = 100 * sum(adecuado, na.rm = FALSE) /
      sum(pea, na.rm = FALSE),
    tasa_peso_fijo = 100 * sum(peso * tasa, na.rm = FALSE),
    .by = fecha
  )

# 4. Estimate standard errors and rolling quarters ----

# Cada mes es una muestra distinta de UPM, así que el error estándar de una
# diferencia entre dos meses es la raíz de la suma de las varianzas. En el
# trimestre móvil se juntan tres meses y cada factor se divide para tres.

estimar_tasa <- function(meses) {
  pea |>
    filter(fecha %in% meses) |>
    mutate(upm_mes = paste(fecha, upm), peso = fexp / length(meses)) |>
    as_survey_design(ids = upm_mes, strata = estrato, weights = peso) |>
    summarise(tasa = survey_mean(adecuado, vartype = "se")) |>
    mutate(tasa = 100 * tasa, tasa_se = 100 * tasa_se)
}

periodos <- list(
  "Octubre de 2026" = mes_antes,
  "Noviembre de 2026" = mes_salto,
  "Noviembre de 2025" = mes_anio_antes,
  "Agosto a octubre de 2026" = mes_antes - months(2:0),
  "Septiembre a noviembre de 2026" = mes_salto - months(2:0),
  "Septiembre a noviembre de 2025" = mes_anio_antes - months(2:0)
)

tasa_periodos <- periodos |>
  map(estimar_tasa) |>
  list_rbind(names_to = "periodo")

# 5. Write outputs ----

write_csv(salto_categoria, "outputs/tables/salto_por_categoria.csv")
write_csv(salto_rama, "outputs/tables/salto_por_rama.csv")

salto_condicion |>
  bind_rows(
    horas_40 |>
      pivot_wider(names_from = fecha, values_from = jornada_completa) |>
      rename(octubre = 1, noviembre = 2) |>
      mutate(cambio = noviembre - octubre, condact = 99)
  ) |>
  write_csv("outputs/tables/salto_por_condicion.csv")

bind_rows(
  tasa_periodos,
  tasa_peso_fijo |>
    pivot_longer(-fecha, names_to = "medida", values_to = "tasa") |>
    mutate(periodo = format(fecha, "%Y-%m"), .keep = "unused")
) |>
  write_csv("outputs/tables/salto_pruebas.csv")

message("Detalle del salto de noviembre en outputs/tables/")
