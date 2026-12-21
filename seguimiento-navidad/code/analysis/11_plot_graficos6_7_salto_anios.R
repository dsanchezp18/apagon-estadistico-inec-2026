# ============================================================
# Gráficos 6 y 7. Cambio de octubre a noviembre, 2021 a 2026
# Author: Daniel Sanchez
# Purpose: Comparar el cambio de octubre a noviembre de 2026 en las
#   personas con empleo adecuado con el de 2021 a 2025, por categoría de
#   ocupación (gráfico 6) y por rama (gráfico 7). Cada fila es una
#   categoría o rama; los puntos grises son 2021 a 2025 y el rojo es 2026.
#   En el gráfico 7 van las ramas que más cambian en 2026.
# Inputs:  data/final/salto_anios.rds
# Outputs: outputs/graphs/grafico6.png, outputs/graphs/grafico6.svg,
#   outputs/graphs/grafico7.png, outputs/graphs/grafico7.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(ggplot2)

source("../code/functions/tema.R")

anio_actual <- 2026
ramas_mostradas <- 10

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

ramas_top <- salto_anios$rama |>
  filter(anio == anio_actual) |>
  slice_max(abs(cambio), n = ramas_mostradas) |>
  pull(rama)

rama_datos <- salto_anios$rama |>
  filter(rama %in% ramas_top) |>
  mutate(
    cambio_miles = cambio / 1000,
    grupo = if_else(anio == anio_actual, "2026", "2021 a 2025"),
    orden = if_else(anio == anio_actual, cambio_miles, NA_real_),
    rama_nombre = fct_reorder(
      rama_nombre,
      orden,
      .fun = \(x) sum(x, na.rm = TRUE),
      .na_rm = TRUE
    )
  )

# 3. Plot ----

# Los puntos de 2021 a 2025 van debajo y algo transparentes para que el de
# 2026 se lea encima.

grafico6 <- ggplot(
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

grafico7 <- ggplot(
  rama_datos,
  aes(x = cambio_miles, y = rama_nombre, colour = grupo)
) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey60") +
  geom_point(
    data = filter(rama_datos, grupo == "2021 a 2025"),
    size = 3,
    alpha = 0.6
  ) +
  geom_point(data = filter(rama_datos, grupo == "2026"), size = 4) +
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
  "outputs/graphs/grafico6.png",
  grafico6,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico6.svg",
  grafico6,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

ggsave(
  "outputs/graphs/grafico7.png",
  grafico7,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico7.svg",
  grafico7,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

message("Gráficos 6 y 7 guardados en outputs/graphs/")
