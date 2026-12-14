# ============================================================
# Gráfico 5. Empleos creados por tipo de empleo
# Author: Daniel Sanchez
# Purpose: Barras horizontales con el porcentaje de los empleos creados en un
#   año (diciembre contra diciembre) que le corresponde a cada tipo de empleo.
#   Para otro año, se cambia anio_grafico (por ejemplo, 2026 cuando el INEC
#   publique diciembre de 2026).
# Inputs:  data/intermediate/enemdu_empleo_sector_creacion.rds
# Outputs: outputs/graphs/grafico5.png, outputs/graphs/grafico5.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(ggplot2)

source("code/functions/tema.R")

anio_grafico <- 2025

# 1. Read inputs ----

empleo_creado <- readRDS("data/intermediate/enemdu_empleo_sector_creacion.rds")

# 2. Prepare data ----

# Los sectores van de mayor a menor porcentaje, de arriba hacia abajo.

grafico5_datos <- empleo_creado |>
  filter(anio == anio_grafico) |>
  mutate(
    valor = 100 * participacion_creacion,
    sector = fct_reorder(sector, valor),
    etiqueta = porcentaje_es(valor, accuracy = 1)
  )

# 3. Plot ----

grafico5 <- ggplot(grafico5_datos, aes(x = valor, y = sector)) +
  geom_col(fill = color_barra, width = 0.65) +
  geom_text(aes(label = etiqueta), hjust = -0.15, size = 4.2, colour = "grey20") +
  scale_x_continuous(
    limits = c(0, 105),
    breaks = seq(0, 100, 25),
    expand = c(0, 0)
  ) +
  labs(x = "Porcentaje de los empleos creados (%)", y = NULL) +
  theme_grafico()

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico5.png",
  grafico5,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico5.svg",
  grafico5,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

message("Gráfico 5 guardado en outputs/graphs/")
