# ============================================================
# Salto del empleo adecuado con distintos factores de expansión
# Author: Daniel Sanchez
# Purpose: Medir cuánto del salto de octubre a noviembre de 2026 depende de
#   los factores de expansión (fexp: a cuántas personas representa cada
#   encuestado). Encuentra el sector (UPM) que más aporta al salto y
#   recalcula la tasa de octubre y noviembre sin ese sector, con los
#   factores recortados a tres veces la mediana de su estrato, con el mismo
#   peso para cada persona dentro de su estrato y sin factores. Para cada
#   versión con factores calcula el error estándar con el diseño de la
#   encuesta (UPM, estrato) y la prueba del INEC. Además compara noviembre
#   de 2025 y de 2026 en los hogares que respondieron los dos años. De aquí
#   sale la tabla 2 del artículo.
# Inputs:  data/raw/enemdu_persona_2025_11.csv,
#   data/raw/enemdu_persona_2026_10.csv, data/raw/enemdu_persona_2026_11.csv
# Outputs: outputs/tables/robustez_pesos.csv (tabla 2),
#   outputs/tables/robustez_pesos_sectores.csv (aporte de cada sector),
#   outputs/tables/robustez_pesos_panel.csv (hogares de los dos años)
# ============================================================

# 0. Setup ----

library(dplyr)
library(purrr)
library(readr)
library(srvyr)
library(tidyr)

options(survey.lonely.psu = "adjust")

periodos <- c("2025_11", "2026_10", "2026_11")
tope_recorte <- 3
z_95 <- qnorm(0.975)

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# Solo la PEA (condact de 1 a 8); condact 1 es empleo adecuado. id_hogar
# identifica al mismo hogar entre años, porque incluye la UPM, el panel y
# la vivienda.

personas <- periodos |>
  map(\(periodo) {
    read_delim(
      paste0("data/raw/enemdu_persona_", periodo, ".csv"),
      delim = ";",
      col_types = cols(.default = col_character()),
      col_select = c(upm, estrato, fexp, condact, id_vivienda, id_hogar)
    ) |>
      mutate(periodo = periodo)
  }) |>
  list_rbind() |>
  mutate(
    fexp = parse_number(fexp, locale = locale(decimal_mark = ",")),
    condact = as.numeric(condact)
  ) |>
  filter(condact %in% 1:8) |>
  mutate(adecuado = as.numeric(condact == 1))

octubre <- filter(personas, periodo == "2026_10")
noviembre <- filter(personas, periodo == "2026_11")
noviembre_2025 <- filter(personas, periodo == "2025_11")

# 2. Calculate estimates ----

# Aporte de cada sector de noviembre al salto: lo que su empleo adecuado
# suma por encima de la tasa de octubre, sobre la PEA expandida de
# noviembre. Los aportes de todos los sectores suman el salto.

tasa_octubre <- 100 * sum(octubre$fexp * octubre$adecuado, na.rm = FALSE) /
  sum(octubre$fexp, na.rm = FALSE)

sectores <- noviembre |>
  mutate(mediana_estrato = median(fexp, na.rm = FALSE), .by = estrato) |>
  summarise(
    viviendas = n_distinct(id_vivienda),
    personas_pea = n(),
    con_adecuado = sum(adecuado, na.rm = FALSE),
    factor_promedio = mean(fexp, na.rm = FALSE),
    veces_mediana = mean(fexp / mediana_estrato, na.rm = FALSE),
    pea_representada = sum(fexp, na.rm = FALSE),
    aporte = sum(fexp * (100 * adecuado - tasa_octubre), na.rm = FALSE),
    .by = c(upm, estrato)
  ) |>
  mutate(aporte = aporte / sum(pea_representada)) |>
  arrange(desc(aporte))

sector_mayor <- sectores$upm[1]

# Cuatro maneras de tratar los factores. Al recortar, el total de cada mes
# se mantiene; con el mismo peso por estrato, cada persona recibe el total
# de su estrato dividido para sus encuestados.

con_versiones <- function(datos) {
  datos |>
    mutate(
      mediana_estrato = median(fexp, na.rm = FALSE),
      peso_recortado = pmin(fexp, tope_recorte * mediana_estrato),
      peso_estrato = sum(fexp, na.rm = FALSE) / n(),
      .by = estrato
    ) |>
    mutate(
      peso_recortado = peso_recortado * sum(fexp) / sum(peso_recortado),
      peso_sin_sector = if_else(upm == sector_mayor, 0, fexp),
      peso_oficial = fexp,
      peso_ninguno = 1
    )
}

versiones <- bind_rows(con_versiones(octubre), con_versiones(noviembre)) |>
  pivot_longer(
    c(peso_oficial, peso_sin_sector, peso_recortado, peso_estrato, peso_ninguno),
    names_to = "version",
    names_prefix = "peso_",
    values_to = "peso"
  ) |>
  filter(peso > 0)

# Tasa y error estándar de cada versión y mes con el diseño de la encuesta.

tasas <- versiones |>
  group_by(version, periodo) |>
  group_modify(\(datos, clave) {
    datos |>
      as_survey_design(ids = upm, strata = estrato, weights = peso, nest = TRUE) |>
      summarise(tasa = survey_mean(adecuado, vartype = "se"))
  }) |>
  ungroup() |>
  mutate(tasa = 100 * tasa, tasa_se = 100 * tasa_se)

# Prueba del INEC: diferencia entre meses dividida para la raíz de la suma
# de las varianzas, comparada con 1,96. La versión sin factores no
# representa al país y se deja sin prueba.

robustez <- tasas |>
  pivot_wider(names_from = periodo, values_from = c(tasa, tasa_se)) |>
  mutate(
    salto = tasa_2026_11 - tasa_2026_10,
    salto_se = sqrt(tasa_se_2026_10^2 + tasa_se_2026_11^2),
    z = if_else(version == "ninguno", NA_real_, salto / salto_se),
    significativo = abs(z) > z_95
  ) |>
  arrange(desc(salto))

# Hogares que respondieron en noviembre de 2025 y en noviembre de 2026,
# cada año con su propio factor.

hogares_panel <- intersect(noviembre_2025$id_hogar, noviembre$id_hogar)

panel <- bind_rows(noviembre_2025, noviembre) |>
  filter(id_hogar %in% hogares_panel) |>
  summarise(
    hogares = n_distinct(id_hogar),
    tasa = 100 * sum(fexp * adecuado, na.rm = FALSE) /
      sum(fexp, na.rm = FALSE),
    .by = periodo
  )

# 3. Write outputs ----

write_csv(robustez, "outputs/tables/robustez_pesos.csv")
write_csv(sectores, "outputs/tables/robustez_pesos_sectores.csv")
write_csv(panel, "outputs/tables/robustez_pesos_panel.csv")

message("Salto del empleo adecuado con distintos factores guardado")
