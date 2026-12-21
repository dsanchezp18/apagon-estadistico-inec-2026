# ============================================================
# Empleo adecuado y desempleo por provincia antes de las elecciones
# Author: Daniel Sanchez
# Purpose: Estimar la tasa de empleo adecuado y la de desempleo de cada
#   provincia juntando los meses de junio a octubre, los que no se
#   publicaron antes de las elecciones del 29 de noviembre de 2026, y
#   compararlas con los mismos meses de 2025. La ENEMDU mensual no es
#   representativa por provincia, pero junta cinco meses se acerca a la
#   muestra anual, que sí lo es. Cada mes entra con su factor dividido para
#   cinco, y la UPM y el estrato se separan por mes. Dibuja el gráfico 9.
# Inputs:  data/intermediate/enemdu_pea.rds
# Outputs: data/final/provincias.rds, outputs/tables/provincias.csv,
#   outputs/graphs/grafico9.png, outputs/graphs/grafico9.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(readr)
library(srvyr)
library(tidyr)

source("../code/functions/tema.R")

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

# 4. Plot ----

# Cambio de cada provincia con su intervalo de 95 %. Las provincias cuyo
# intervalo no toca el cero van en el color de acento.

grafico9_datos <- cambio_provincia |>
  mutate(
    provincia_nombre = reorder(provincia_nombre, cambio_adecuado),
    inferior = cambio_adecuado - 1.96 * cambio_adecuado_se,
    superior = cambio_adecuado + 1.96 * cambio_adecuado_se,
    lectura = if_else(significativo, "Significativo", "No significativo")
  )

grafico9 <- ggplot(
  grafico9_datos,
  aes(x = cambio_adecuado, y = provincia_nombre, colour = lectura)
) +
  geom_vline(xintercept = 0, colour = "grey40", linewidth = 0.4) +
  geom_errorbar(
    aes(xmin = inferior, xmax = superior),
    orientation = "y",
    width = 0,
    linewidth = 0.6
  ) +
  geom_point(size = 2.4) +
  scale_colour_manual(
    values = c("Significativo" = color_acento, "No significativo" = color_gris)
  ) +
  scale_x_continuous(labels = \(x) numero_es(x, accuracy = 1)) +
  labs(
    x = "Cambio del empleo adecuado frente a 2025 (puntos porcentuales)",
    y = NULL,
    colour = NULL
  ) +
  theme_grafico() +
  theme(
    legend.position = "bottom",
    axis.text.y = element_text(size = 9),
    axis.text.x = element_text(angle = 0, hjust = 0.5)
  )

# 5. Write outputs ----

saveRDS(
  list(tasas = tasas_provincia, cambio = cambio_provincia),
  "data/final/provincias.rds"
)

write_csv(cambio_provincia, "outputs/tables/provincias.csv")

ggsave(
  "outputs/graphs/grafico9.png",
  grafico9,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto * 1.3, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico9.svg",
  grafico9,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto * 1.3, units = "in"
)

message("Tasas por provincia y gráfico 9 guardados")
