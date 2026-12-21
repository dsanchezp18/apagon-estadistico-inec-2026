# ============================================================
# Reproducción de las pruebas de significancia del INEC
# Author: Daniel Sanchez
# Purpose: Comprobar que el diseño muestral que usamos para los intervalos
#   da los mismos resultados que el INEC publica en sus boletines. El
#   documento de diseño muestral (tabla 7) pide declarar upm, estrato y
#   fexp y estimar la varianza con el último conglomerado y la
#   linealización de Taylor, que es lo que hace srvyr por defecto. Se
#   reproducen las tres frases de significancia de los boletines de junio y
#   noviembre de 2026.
# Inputs:  data/intermediate/enemdu_pea.rds (PEA de todos los meses)
# Outputs: outputs/tables/pruebas_boletin_inec.csv (las tres pruebas)
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readr)
library(srvyr)
library(survey)
library(tidyr)

# Una UPM sola en su estrato aporta varianza cero en vez de romper el
# cálculo.

options(survey.lonely.psu = "adjust")

mes_boletin <- ymd("2026-11-01")

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

pea <- readRDS("data/intermediate/enemdu_pea.rds")

# 2. Prepare data ----

# El desempleo junta el desempleo abierto (condact 7) y el oculto (8).

pea <- pea |>
  mutate(desempleo = as.numeric(condact %in% 7:8))

# 3. Calculate estimates ----

# Tasa de desempleo de cada mes con su error estándar. Junio y noviembre de
# 2025 y 2026 son muestras distintas, así que el error de la diferencia
# entre años es la raíz de la suma de las varianzas.

desempleo_mes <- pea |>
  filter(month(fecha) %in% c(6, 11), year(fecha) >= 2025) |>
  as_survey_design(ids = upm, strata = estrato, weights = fexp) |>
  group_by(fecha) |>
  summarise(tasa = survey_mean(desempleo, vartype = "se")) |>
  mutate(mes = month(fecha), anio = year(fecha))

pruebas_anio <- desempleo_mes |>
  select(mes, anio, tasa, tasa_se) |>
  pivot_wider(names_from = anio, values_from = c(tasa, tasa_se)) |>
  transmute(
    prueba = if_else(
      mes == 6,
      "Desempleo, junio de 2026 frente a junio de 2025",
      "Desempleo, noviembre de 2026 frente a noviembre de 2025"
    ),
    dice_inec = "No significativa",
    diferencia = 100 * (tasa_2026 - tasa_2025),
    error_estandar = 100 * sqrt(tasa_se_2025^2 + tasa_se_2026^2)
  )

# Mujeres frente a hombres en un mismo mes: las dos tasas salen de la misma
# muestra, así que la diferencia necesita su covarianza. srvyr no la
# entrega, por eso se usa svyby() y svycontrast() del paquete survey.

diseno_noviembre <- svydesign(
  ids = ~upm,
  strata = ~estrato,
  weights = ~fexp,
  data = filter(pea, fecha == mes_boletin),
  nest = TRUE
)

desempleo_sexo <- svyby(
  ~desempleo,
  ~sexo,
  diseno_noviembre,
  svymean,
  covmat = TRUE
)

brecha_sexo <- svycontrast(desempleo_sexo, c(-1, 1))

prueba_sexo <- tibble(
  prueba = "Desempleo de mujeres frente a hombres, noviembre de 2026",
  dice_inec = "Significativa",
  diferencia = 100 * as.numeric(coef(brecha_sexo)),
  error_estandar = 100 * as.numeric(SE(brecha_sexo))
)

# Una diferencia es significativa al 5 % si está a más de 1,96 errores
# estándar de cero.

pruebas <- bind_rows(pruebas_anio, prueba_sexo) |>
  mutate(
    z = diferencia / error_estandar,
    resultado = if_else(abs(z) > 1.96, "Significativa", "No significativa")
  )

# 4. Write outputs ----

write_csv(pruebas, "outputs/tables/pruebas_boletin_inec.csv")

message("Pruebas del boletín en outputs/tables/")
