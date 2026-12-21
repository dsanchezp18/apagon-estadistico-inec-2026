# ============================================================
# Gráfico 3. Cambio de octubre a noviembre por categoría, 2021 a 2026
# Author: Daniel Sanchez
# Purpose: Comparar el cambio de octubre a noviembre de 2026 en las
#   personas con empleo adecuado con el de 2021 a 2025, por categoría de
#   ocupación. Cada fila es una categoría; los puntos grises son 2021 a 2025
#   y el rojo es 2026. El mismo cambio por rama está en
#   20_plot_recorte_rama.R.
# Inputs:  data/final/salto_anios.rds (cambio por año y categoría)
# Outputs: outputs/graphs/grafico3.png, outputs/graphs/grafico3.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(ggplot2)

source("../code/functions/tema.R")

anio_actual <- 2026

colores_anio <- c("2021 a 2025" = color_gris, "2026" = color_acento)

# 1. Read inputs ----

salto_anios <- readRDS("data/final/salto_anios.rds")

# 2. Prepare data ----

# Cambio en miles de personas. Las filas se ordenan por el cambio de 2026.
# La categoría de empleado tercerizado solo existe en 2025 y se deja fuera.

categoria_datos <- salto_anios$categoria |>
  filter(categoria != 3) |>
  mutate(
    cambio_miles = cambio / 1000,
    grupo = if_else(anio == anio_actual, "2026", "2021 a 2025"),
    orden = if_else(anio == anio_actual, cambio_miles, NA_real_),
    categoria_nombre = fct_reorder(
      categoria_nombre,
      orden,
      .fun = \(x) sum(x, na.rm = TRUE),
      .na_rm = TRUE
    )
  )

# 3. Plot ----

# Los puntos de 2021 a 2025 van debajo y algo transparentes para que el de
# 2026 se lea encima.

grafico3 <- ggplot(
  categoria_datos,
  aes(x = cambio_miles, y = categoria_nombre, colour = grupo)
) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey60") +
  geom_point(
    data = filter(categoria_datos, grupo == "2021 a 2025"),
    size = 3,
    alpha = 0.6
  ) +
  geom_point(data = filter(categoria_datos, grupo == "2026"), size = 4) +
  scale_colour_manual(values = colores_anio, name = NULL) +
  scale_x_continuous(labels = \(x) numero_es(x, accuracy = 1)) +
  labs(
    x = "Cambio de octubre a noviembre (miles de personas)",
    y = NULL
  ) +
  theme_grafico() +
  theme(legend.position = "bottom")

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico3.png",
  grafico3,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/grafico3.svg",
  grafico3,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

message("Gráfico 3 guardado en outputs/graphs/")
