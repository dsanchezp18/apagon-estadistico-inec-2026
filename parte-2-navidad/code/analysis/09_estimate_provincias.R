# ============================================================
# Empleo adecuado y desempleo por provincia antes de las elecciones
# Author: Daniel Sanchez
# Purpose: Estimar la tasa de empleo adecuado y la de desempleo de cada
#   provincia juntando los meses de junio a octubre, los que no se
#   publicaron antes de las elecciones del 29 de noviembre de 2026, y
#   compararlas con los mismos meses de 2025. La ENEMDU mensual no es
#   representativa por provincia, pero juntar cinco meses se acerca a la
#   muestra anual, que sí lo es. Cada mes entra con su factor dividido para
#   cinco, y la UPM y el estrato se separan por mes. El gráfico sale en
#   22_plot_recorte_provincias.R.
# Inputs:  data/intermediate/enemdu_pea.rds (PEA mensual de la ENEMDU)
# Outputs: data/final/provincias.rds, outputs/tables/provincias.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(srvyr)
library(tidyr)

meses_campana <- 6:10
meses_en_muestra <- length(meses_campana)

dir.create("data/final", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# Nombres de las 24 provincias por su código del INEC.

provincias <- tibble(
  provincia = sprintf("%02d", 1:24),
  provincia_nombre = c(
    "Azuay", "Bolívar", "Cañar", "Carchi", "Cotopaxi", "Chimborazo",
    "El Oro", "Esmeraldas", "Guayas", "Imbabura", "Loja", "Los Ríos",
    "Manabí", "Morona Santiago", "Napo", "Pastaza", "Pichincha",
    "Tungurahua", "Zamora Chinchipe", "Galápagos", "Sucumbíos",
    "Orellana", "Santo Domingo de los Tsáchilas", "Santa Elena"
  )
)

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Prepare data ----

pea_campana <- pea |>
  filter(year(fecha) %in% 2025:2026, month(fecha) %in% meses_campana) |>
  mutate(
    anio = as.character(year(fecha)),
    adecuado = as.numeric(adecuado),
    desempleo = as.numeric(condact %in% 7:8),
    peso = fexp / meses_en_muestra,
    upm_mes = paste(fecha, upm),
    estrato_mes = paste(fecha, estrato)
  )

diseno <- pea_campana |>
  as_survey_design(
    ids = upm_mes,
    strata = estrato_mes,
    weights = peso,
    nest = TRUE
  )

# 3. Calculate estimates ----

tasas_provincia <- diseno |>
  group_by(anio, provincia) |>
  summarise(
    adecuado = survey_mean(adecuado, vartype = "se"),
    desempleo = survey_mean(desempleo, vartype = "se"),
    pea_muestra = unweighted(n())
  ) |>
  ungroup() |>
  mutate(across(c(adecuado, adecuado_se, desempleo, desempleo_se), \(x) {
    100 * x
  }))

# Cada año es una muestra distinta, así que el error del cambio es la raíz
# de la suma de las varianzas. Un cambio es significativo al 95 % si su
# valor absoluto supera 1,96 errores estándar.

cambio_provincia <- tasas_provincia |>
  pivot_wider(
    id_cols = provincia,
    names_from = anio,
    values_from = c(adecuado, adecuado_se, desempleo, desempleo_se)
  ) |>
  mutate(
    cambio_adecuado = adecuado_2026 - adecuado_2025,
    cambio_adecuado_se = sqrt(adecuado_se_2025^2 + adecuado_se_2026^2),
    significativo = abs(cambio_adecuado) > 1.96 * cambio_adecuado_se,
    cambio_desempleo = desempleo_2026 - desempleo_2025,
    cambio_desempleo_se = sqrt(desempleo_se_2025^2 + desempleo_se_2026^2)
  ) |>
  left_join(provincias, by = join_by(provincia))

# 4. Write outputs ----

saveRDS(
  list(tasas = tasas_provincia, cambio = cambio_provincia),
  "data/final/provincias.rds"
)

write_csv(cambio_provincia, "outputs/tables/provincias.csv")

message("Tasas por provincia guardadas en data/final/ y outputs/tables/")
