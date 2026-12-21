# ============================================================
# Empleo adecuado e ingreso en las cinco ciudades grandes, 2023 y 2026
# Author: Daniel Sanchez
# Purpose: Comparar el empleo adecuado y el ingreso laboral de Quito,
#   Guayaquil, Cuenca, Machala y Ambato en los primeros meses de los
#   alcaldes elegidos en 2023 (se posesionaron el 14 de mayo) y en los
#   mismos meses de 2026, antes de las elecciones del 29 de noviembre.
#   Se juntan junio a octubre de cada año: la ENEMDU de un solo mes es
#   chica para una ciudad, y noviembre de 2026 trae el salto sin explicar.
#   Cada mes entra con su factor dividido para cinco, y la UPM y el estrato
#   se separan por mes. El gráfico 6 sale en 16_plot_grafico6_ciudades.R.
# Inputs:  data/intermediate/enemdu_pea.rds (PEA mensual de la ENEMDU)
# Outputs: data/final/ciudades.rds, outputs/tables/ciudades.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(srvyr)
library(tidyr)

meses_comparados <- 6:10
meses_en_muestra <- length(meses_comparados)

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# Las cinco ciudades que la ENEMDU representa por sí solas, por su código
# del INEC.

ciudades <- tibble(
  ciudad = c("170150", "090150", "010150", "070150", "180150"),
  ciudad_nombre = c("Quito", "Guayaquil", "Cuenca", "Machala", "Ambato")
)

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Prepare data ----

pea_ciudades <- pea |>
  filter(year(fecha) %in% c(2023, 2026), month(fecha) %in% meses_comparados) |>
  mutate(
    anio = as.character(year(fecha)),
    adecuado = as.numeric(adecuado),
    peso = fexp / meses_en_muestra,
    upm_mes = paste(fecha, upm),
    estrato_mes = paste(fecha, estrato)
  )

diseno <- pea_ciudades |>
  as_survey_design(
    ids = upm_mes,
    strata = estrato_mes,
    weights = peso,
    nest = TRUE
  )

# 3. Calculate estimates ----

# La tasa se calcula sobre la PEA de cada ciudad. La mediana del ingreso
# laboral es la de las personas con empleo (condact 1 a 6) que reportaron
# ingreso; survey_median() deja fuera los faltantes con na.rm = TRUE.

tasas_ciudad <- diseno |>
  filter(ciudad %in% ciudades$ciudad) |>
  group_by(anio, ciudad) |>
  summarise(
    adecuado = survey_mean(adecuado, vartype = "se"),
    pea_muestra = unweighted(n())
  ) |>
  ungroup() |>
  mutate(across(c(adecuado, adecuado_se), \(x) 100 * x))

ingreso_ciudad <- diseno |>
  filter(ciudad %in% ciudades$ciudad, condact %in% 1:6) |>
  group_by(anio, ciudad) |>
  summarise(
    ingreso_mediana = survey_median(ingreso, na.rm = TRUE, vartype = NULL)
  ) |>
  ungroup()

# Cada año es una muestra distinta, así que el error del cambio es la raíz
# de la suma de las varianzas. Un cambio es significativo al 95 % si su
# valor absoluto supera 1,96 errores estándar.

cambio_ciudad <- tasas_ciudad |>
  left_join(ingreso_ciudad, by = join_by(anio, ciudad)) |>
  pivot_wider(
    id_cols = ciudad,
    names_from = anio,
    values_from = c(adecuado, adecuado_se, ingreso_mediana, pea_muestra)
  ) |>
  mutate(
    cambio_adecuado = adecuado_2026 - adecuado_2023,
    cambio_adecuado_se = sqrt(adecuado_se_2023^2 + adecuado_se_2026^2),
    significativo = abs(cambio_adecuado) > 1.96 * cambio_adecuado_se
  ) |>
  left_join(ciudades, by = join_by(ciudad))

# 4. Write outputs ----

saveRDS(
  list(tasas = tasas_ciudad, ingreso = ingreso_ciudad, cambio = cambio_ciudad),
  "data/final/ciudades.rds"
)

write_csv(cambio_ciudad, "outputs/tables/ciudades.csv")

message("Tasas por ciudad guardadas en data/final/ y outputs/tables/")
