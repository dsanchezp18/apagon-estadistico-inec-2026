# ============================================================
# Gráfico 6. Empleo adecuado en las cinco ciudades grandes, 2023 y 2026
# Author: Daniel Sanchez
# Purpose: Graficar la tasa de empleo adecuado de Quito, Guayaquil,
#   Cuenca, Machala y Ambato de junio a octubre de 2023, los primeros meses
#   de los alcaldes elegidos ese año, y de los mismos meses de 2026. Las
#   tasas salen de 10_estimate_ciudades.R.
# Inputs:  data/final/ciudades.rds (tasas por ciudad y año)
# Outputs: outputs/graphs/grafico6.png, outputs/graphs/grafico6.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(tidyr)

source("../code/functions/tema.R")

anios_palette <- c("2023" = color_gris, "2026" = color_acento)

# 1. Read inputs ----

cambio_ciudad <- readRDS("data/final/ciudades.rds")$cambio

# 2. Prepare data ----

# Una fila por ciudad y año. Las ciudades van ordenadas por su tasa de
# 2026.

grafico6_datos <- cambio_ciudad |>
  mutate(ciudad_nombre = reorder(ciudad_nombre, adecuado_2026)) |>
  select(ciudad_nombre, adecuado_2023, adecuado_2026) |>
  pivot_longer(
    c(adecuado_2023, adecuado_2026),
    names_to = "anio",
    names_prefix = "adecuado_",
    values_to = "adecuado"
  )

# 3. Plot ----

# El punto de 2023 y el de 2026 de cada ciudad van unidos por una línea.
# La cifra de 2023 va arriba del punto y la de 2026 abajo, para que no se
# monten cuando las dos tasas casi coinciden.

grafico6 <- ggplot(
  grafico6_datos,
  aes(x = adecuado, y = ciudad_nombre)
) +
  geom_line(aes(group = ciudad_nombre), colour = "grey70", linewidth = 1.2) +
  geom_point(aes(colour = anio), size = 3.4) +
  geom_text(
    aes(
      label = numero_es(adecuado),
      colour = anio,
      vjust = if_else(anio == "2023", -1.1, 2.1)
    ),
    size = 3.4,
    show.legend = FALSE
  ) +
  scale_colour_manual(
    values = anios_palette,
    labels = c(
      "2023" = "Junio a octubre de 2023",
      "2026" = "Junio a octubre de 2026"
    )
  ) +
  scale_x_continuous(
    limits = c(38, 70),
    labels = \(x) numero_es(x, accuracy = 1)
  ) +
  labs(x = "Tasa de empleo adecuado (% de la PEA)", y = NULL, colour = NULL) +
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

message("Gráfico 6 guardado en outputs/graphs/")
