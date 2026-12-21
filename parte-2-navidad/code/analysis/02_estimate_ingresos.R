# ============================================================
# Ingreso laboral de los ocupados, junio a noviembre de 2025 y 2026
# Author: Daniel Sanchez
# Purpose: Estimar, con los microdatos de la ENEMDU y su diseño muestral,
#   la mediana del ingreso laboral mensual de los ocupados y el porcentaje
#   que gana menos que el salario básico unificado (SBU) del año, por mes,
#   a nivel nacional y por sector (formal e informal). Diseño: conglomerados
#   = upm, estratos = estrato, pesos = fexp (factor de expansión), como en
#   la documentación de la ENEMDU. Cada mes se estima con su propia muestra.
# Inputs:  data/intermediate/enemdu_ocupados.rds (ocupados con ingreso)
# Outputs: data/final/ingresos_ocupados.rds (mediana y bajo el SBU),
#   outputs/tables/ingresos_ocupados.csv (las mismas cifras en CSV)
# ============================================================

# 0. Setup ----

library(dplyr)
library(readr)
library(srvyr)

# Una UPM sola en su estrato aporta varianza cero en vez de romper el
# cálculo.

options(survey.lonely.psu = "adjust")

# SBU vigente: USD 470 en 2025 y USD 482 en 2026 (Acuerdo Ministerial
# MDT-2025-195). Los USD 500 anunciados son para 2027.

sbu <- tibble(anio = c(2025, 2026), sbu = c(470, 482))

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

ocupados <- readRDS("data/intermediate/enemdu_ocupados.rds")

# 2. Prepare data ----

# Solo ocupados con ingreso reportado; los no remunerados no tienen ingreso
# en la base (ver 02_clean_enemdu_microdatos.R).

diseno <- ocupados |>
  filter(!is.na(ingreso)) |>
  left_join(sbu, by = join_by(anio)) |>
  mutate(bajo_sbu = ingreso < sbu) |>
  as_survey_design(ids = upm, strata = estrato, weights = fexp, nest = TRUE)

# 3. Calculate estimates ----

# La misma estimación para el total nacional y para cada sector. El
# servicio doméstico y el no clasificado ("Otros") quedan fuera del detalle
# por sector, pero sí entran en el total.

ingresos_nacional <- diseno |>
  group_by(fecha, anio) |>
  summarise(
    mediana = survey_median(ingreso, vartype = "se"),
    bajo_sbu = survey_mean(bajo_sbu, vartype = "se"),
    n_sin_ponderar = unweighted(n())
  ) |>
  mutate(sector = "Total")

ingresos_sector <- diseno |>
  filter(sector %in% c("Formal", "Informal")) |>
  group_by(fecha, anio, sector) |>
  summarise(
    mediana = survey_median(ingreso, vartype = "se"),
    bajo_sbu = survey_mean(bajo_sbu, vartype = "se"),
    n_sin_ponderar = unweighted(n())
  )

ingresos_ocupados <- bind_rows(ingresos_nacional, ingresos_sector) |>
  mutate(bajo_sbu = 100 * bajo_sbu, bajo_sbu_se = 100 * bajo_sbu_se) |>
  ungroup() |>
  arrange(sector, fecha)

# 4. Write outputs ----

saveRDS(ingresos_ocupados, "data/final/ingresos_ocupados.rds")
write_csv(ingresos_ocupados, "outputs/tables/ingresos_ocupados.csv")

message("Ingresos de los ocupados en data/final/ y outputs/tables/")
