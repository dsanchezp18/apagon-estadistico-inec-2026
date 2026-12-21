# ============================================================
# El salto del empleo adecuado en noviembre de 2026
# Author: Daniel Sanchez
# Purpose: Separar el salto de la tasa de empleo adecuado de noviembre de
#   2026 en dos partes, frente a noviembre de 2025 y a octubre de 2026: la
#   que viene de más personas con empleo adecuado (numerador) y la que viene
#   de una PEA más pequeña (denominador). Además, contar a los ocupados por
#   tramo de ingreso laboral en esos tres meses, con el diseño muestral de
#   la ENEMDU; esos tramos son el gráfico 2.
# Inputs:  data/intermediate/enemdu_poblaciones.rds (poblaciones del tabulado),
#   data/intermediate/enemdu_ocupados.rds (ocupados con ingreso)
# Outputs: data/final/tramos_ingreso.rds (para el gráfico 2),
#   outputs/tables/descomposicion_noviembre.csv (numerador y denominador),
#   outputs/tables/tramos_ingreso.csv (ocupados por tramo)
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

mes_salto <- ymd("2026-11-01")
meses_tramos <- ymd(c("2025-11-01", "2026-10-01", "2026-11-01"))

# Los tramos usan el salario básico de 2026 (USD 482) como uno de los
# cortes.

tramos_corte <- c(-Inf, 199.99, 399.99, 481.99, 599.99, 799.99, Inf)
tramos_nombre <- c(
  "Menos de 200", "200 a 399", "400 a 481", "482 a 599", "600 a 799",
  "800 o más"
)

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

poblaciones <- readRDS("data/intermediate/enemdu_poblaciones.rds")
ocupados <- readRDS("data/intermediate/enemdu_ocupados.rds")

# 2. Calculate the decomposition ----

# La tasa es empleo adecuado / PEA. La tasa "con la PEA de antes" usa el
# empleo adecuado del mes del salto y la PEA del mes de comparación: la
# diferencia con la tasa de antes es el efecto del numerador, y el resto
# del salto es el efecto del denominador.

tasa_partes <- poblaciones |>
  filter(poblacion %in% c("Empleo adecuado", "PEA", "PEI")) |>
  pivot_wider(names_from = poblacion, values_from = personas) |>
  rename(adecuado = `Empleo adecuado`, pea = PEA, pei = PEI)

despues <- tasa_partes |>
  filter(fecha == mes_salto)

descomposicion <- tasa_partes |>
  filter(fecha %in% c(mes_salto - years(1), mes_salto - months(1))) |>
  transmute(
    comparacion = format(fecha, "%Y-%m"),
    tasa_antes = 100 * adecuado / pea,
    tasa_despues = 100 * despues$adecuado / despues$pea,
    tasa_pea_antes = 100 * despues$adecuado / pea,
    cambio_tasa = tasa_despues - tasa_antes,
    efecto_numerador = tasa_pea_antes - tasa_antes,
    efecto_denominador = tasa_despues - tasa_pea_antes,
    cambio_adecuado = despues$adecuado - adecuado,
    cambio_pea = despues$pea - pea,
    cambio_pei = despues$pei - pei
  )

# 3. Count employed people by income bracket ----

# Solo los ocupados con un ingreso laboral reportado. Cada tramo es un
# total poblacional con su error estándar.

tramos_ingreso <- ocupados |>
  filter(fecha %in% meses_tramos, !is.na(ingreso)) |>
  mutate(
    tramo = cut(ingreso, breaks = tramos_corte, labels = tramos_nombre)
  ) |>
  as_survey_design(ids = upm, strata = estrato, weights = fexp, nest = TRUE) |>
  group_by(fecha, tramo) |>
  summarise(
    ocupados = survey_total(vartype = "se"),
    n_sin_ponderar = unweighted(n())
  ) |>
  ungroup()

# 4. Write outputs ----

saveRDS(tramos_ingreso, "data/final/tramos_ingreso.rds")
write_csv(descomposicion, "outputs/tables/descomposicion_noviembre.csv")
write_csv(tramos_ingreso, "outputs/tables/tramos_ingreso.csv")

message("Descomposición y tramos de ingreso en data/final/ y outputs/tables/")
