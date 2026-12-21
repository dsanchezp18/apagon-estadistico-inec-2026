# ============================================================
# Recorte. Cambio del empleo adecuado por provincia frente a 2025
# Author: Daniel Sanchez
# Purpose: Graficar el cambio de la tasa de empleo adecuado de cada
#   provincia, de junio a octubre de 2025 a los mismos meses de 2026, con
#   su intervalo de confianza al 95 %. Las tasas salen de
#   09_estimate_provincias.R. El gráfico se recortó del artículo.
# Inputs:  data/final/provincias.rds (cambio por provincia)
# Outputs: outputs/graphs/recorte_provincias.png y .svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)

source("../code/functions/tema.R")

# 1. Read inputs ----

cambio_provincia <- readRDS("data/final/provincias.rds")$cambio

# 2. Prepare data ----

# Las provincias van ordenadas por su cambio. El intervalo de 95 % es el
# cambio más o menos 1,96 errores estándar; las provincias cuyo intervalo
# no toca el cero van en el color de acento.

recorte_datos <- cambio_provincia |>
  mutate(
    provincia_nombre = reorder(provincia_nombre, cambio_adecuado),
    inferior = cambio_adecuado - 1.96 * cambio_adecuado_se,
    superior = cambio_adecuado + 1.96 * cambio_adecuado_se,
    lectura = if_else(significativo, "Significativo", "No significativo")
  )

# 3. Plot ----

recorte_provincias <- ggplot(
  recorte_datos,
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

# 4. Write outputs ----

ggsave(
  "outputs/graphs/recorte_provincias.png",
  recorte_provincias,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto * 1.3, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/recorte_provincias.svg",
  recorte_provincias,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto * 1.3, units = "in"
)

message("Recorte de provincias guardado en outputs/graphs/")
