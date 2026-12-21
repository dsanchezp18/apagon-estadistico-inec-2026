# ============================================================
# Tasa de empleo adecuado con y sin el factor de expansión
# Author: Daniel Sanchez
# Purpose: Comparar cada mes de 2026 la tasa de empleo adecuado de los
#   encuestados, sin ponderar, con la tasa oficial, que usa el factor de
#   expansión (fexp: a cuántas personas representa cada encuestado). La
#   diferencia entre las dos se redujo a la mitad en noviembre de 2026, como
#   notó Gerardo Verdecia en X. Además, para octubre y noviembre de 2026,
#   divide a los encuestados en cinco grupos según su factor y calcula cuánto
#   pesa cada grupo en la tasa oficial y su tasa de empleo adecuado.
# Inputs:  data/intermediate/enemdu_pea.rds (PEA mensual de la ENEMDU)
# Outputs: data/final/brecha_pesos.rds, outputs/tables/brecha_pesos.csv,
#   outputs/tables/brecha_pesos_quintiles.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)

anio_salto <- 2026
meses_salto <- c(10, 11)

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Calculate estimates ----

# La tasa sin ponderar cuenta a cada encuestado una vez; la oficial cuenta a
# cada uno tantas veces como su factor. No hay factores faltantes en la PEA,
# así que na.rm = FALSE no deja fuera a nadie.

brecha_pesos <- pea |>
  filter(year(fecha) == anio_salto) |>
  summarise(
    pea_encuestada = n(),
    tasa_sin_ponderar = 100 * mean(adecuado, na.rm = FALSE),
    tasa_oficial = 100 * sum(fexp * adecuado, na.rm = FALSE) /
      sum(fexp, na.rm = FALSE),
    factor_promedio = mean(fexp, na.rm = FALSE),
    .by = fecha
  ) |>
  mutate(brecha = tasa_sin_ponderar - tasa_oficial) |>
  arrange(fecha)

# Cada mes, los encuestados se ordenan por su factor y se parten en cinco
# grupos con el mismo número de personas. El peso del grupo es la parte de
# la PEA expandida que representa.

quintiles_factor <- pea |>
  filter(year(fecha) == anio_salto, month(fecha) %in% meses_salto) |>
  mutate(quintil = ntile(fexp, 5), .by = fecha) |>
  summarise(
    factor_promedio = mean(fexp, na.rm = FALSE),
    peso_en_tasa = sum(fexp, na.rm = FALSE),
    tasa_sin_ponderar = 100 * mean(adecuado, na.rm = FALSE),
    .by = c(fecha, quintil)
  ) |>
  mutate(peso_en_tasa = 100 * peso_en_tasa / sum(peso_en_tasa), .by = fecha) |>
  arrange(quintil, fecha)

# 3. Write outputs ----

saveRDS(brecha_pesos, "data/final/brecha_pesos.rds")
write_csv(brecha_pesos, "outputs/tables/brecha_pesos.csv")
write_csv(quintiles_factor, "outputs/tables/brecha_pesos_quintiles.csv")

message("Brecha entre la tasa sin ponderar y la oficial guardada")
