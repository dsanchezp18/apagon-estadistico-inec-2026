# ============================================================
# Intervalos de confianza de las tasas mensuales de 2026
# Author: Daniel Sanchez
# Purpose: Estimar, con el diseño muestral de la ENEMDU (upm, estrato,
#   fexp), la tasa de desempleo y la de empleo adecuado de cada mes de enero
#   a noviembre de 2026, con su intervalo de confianza de 95 %. Las dos son
#   porcentajes de la población económicamente activa (PEA). Las usa el texto
#   del artículo.
# Inputs:  data/intermediate/enemdu_pea.rds
# Outputs: data/final/intervalos_2026.rds,
#   outputs/tables/intervalos_2026.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(srvyr)
library(tidyr)

options(survey.lonely.psu = "adjust")

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)

anio_intervalos <- 2026

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Prepare data ----

# El desempleo junta el desempleo abierto (condact 7) y el oculto (8).

pea_2026 <- pea |>
  filter(year(fecha) == anio_intervalos) |>
  mutate(
    desempleo = condact %in% 7:8,
    upm_mes = paste(fecha, upm),
    estrato_mes = paste(fecha, estrato)
  )

# 3. Calculate estimates ----

# Cada mes es una muestra propia: la misma UPM en dos meses cuenta como dos
# conglomerados distintos, y los estratos también se separan por mes.

intervalos <- pea_2026 |>
  as_survey_design(ids = upm_mes, strata = estrato_mes, weights = fexp) |>
  group_by(fecha) |>
  summarise(
    desempleo = survey_mean(desempleo, vartype = "ci"),
    adecuado = survey_mean(adecuado, vartype = "ci")
  ) |>
  rename(desempleo_valor = desempleo, adecuado_valor = adecuado) |>
  pivot_longer(-fecha, names_to = c("tasa", ".value"), names_sep = "_") |>
  transmute(
    fecha,
    tasa = if_else(tasa == "desempleo", "Desempleo", "Empleo adecuado"),
    valor = 100 * valor,
    inferior = 100 * low,
    superior = 100 * upp
  )

# 4. Write outputs ----

saveRDS(intervalos, "data/final/intervalos_2026.rds")
write_csv(intervalos, "outputs/tables/intervalos_2026.csv")

message("Intervalos de 2026 en data/final/ y outputs/tables/")
