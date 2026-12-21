# ============================================================
# Recorte. Cambio de octubre a noviembre por rama, 2021 a 2026
# Author: Daniel Sanchez
# Purpose: Comparar el cambio de octubre a noviembre de 2026 en las
#   personas con empleo adecuado con el de 2021 a 2025, por rama de
#   actividad. Van las diez ramas que más cambian en 2026; los puntos grises
#   son 2021 a 2025 y el rojo es 2026. Salió del artículo y se guarda para
#   una nota posterior.
# Inputs:  data/final/salto_anios.rds (cambio por año y rama)
# Outputs: outputs/graphs/recorte_rama.png, outputs/graphs/recorte_rama.svg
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

# Las ramas mostradas son las de mayor cambio en 2026, hacia arriba o hacia
# abajo.

ramas_top <- salto_anios$rama |>
  filter(anio == anio_actual) |>
  slice_max(abs(cambio), n = ramas_mostradas) |>
  pull(rama)

# Cambio en miles de personas. Las filas se ordenan por el cambio de 2026.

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

recorte_rama <- ggplot(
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
  "outputs/graphs/recorte_rama.png",
  recorte_rama,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/recorte_rama.svg",
  recorte_rama,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

message("Recorte por rama guardado en outputs/graphs/")
