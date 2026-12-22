# ============================================================
# Gráfico 5. Pobreza y pobreza extrema por semestre, desde 2021
# Author: Daniel Sanchez
# Purpose: Graficar la pobreza y la pobreza extrema por ingresos a nivel
#   nacional, en junio y diciembre de 2021 a 2026, con su intervalo de
#   confianza al 95 %. Las cifras oficiales del INEC salen de
#   08_estimate_pobreza_semestral.R.
# Inputs:  data/final/pobreza_semestral.rds (pobreza por semestre)
# Outputs: outputs/graphs/grafico5.png, outputs/graphs/grafico5.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(stringr)

source("../code/functions/tema.R")

indicador_palette <- c(
  "Pobreza" = color_barra,
  "Pobreza extrema" = color_acento
)

# 1. Read inputs ----

pobreza_semestral <- readRDS("data/final/pobreza_semestral.rds")$semestral

# 2. Prepare data ----

# Cada punto lleva su valor en formato es-EC, y el eje x muestra el
# semestre en dos líneas: "Jun." o "Dic." arriba y el año abajo.

grafico5_datos <- pobreza_semestral |>
  mutate(
    etiqueta = numero_es(incidencia),
    semestre = str_c(
      if_else(month(fecha) == 6, "Jun.", "Dic."),
      "\n",
      year(fecha)
    )
  )

# 3. Plot ----

# Cada punto lleva su intervalo de confianza al 95 % y su valor a la
# derecha, sobre fondo blanco para que no lo tape la línea. El tema no
# muestra leyenda, así que cada serie lleva su nombre junto a la línea.

grafico5 <- ggplot(
  grafico5_datos,
  aes(x = fecha, y = incidencia, colour = indicador)
) +
  geom_linerange(
    aes(ymin = inferior, ymax = superior),
    linewidth = 0.6,
    alpha = 0.5
  ) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.6) +
  geom_label(
    aes(label = etiqueta),
    hjust = 0,
    nudge_x = 22,
    size = 3,
    fill = "white",
    label.size = 0,
    label.padding = unit(0.08, "lines"),
    show.legend = FALSE
  ) +
  annotate(
    "text",
    x = as.Date(c("2023-06-01", "2022-12-01")),
    y = c(34, 2.5),
    label = names(indicador_palette),
    colour = indicador_palette,
    fontface = "bold",
    size = 4
  ) +
  scale_colour_manual(values = indicador_palette, name = NULL) +
  scale_x_date(
    breaks = unique(grafico5_datos$fecha),
    labels = unique(grafico5_datos$semestre),
    expand = expansion(mult = c(0.03, 0.06))
  ) +
  scale_y_continuous(
    limits = c(0, 37),
    breaks = seq(0, 35, 5),
    labels = \(x) numero_es(x, accuracy = 1)
  ) +
  labs(x = NULL, y = "Porcentaje de la población (%)") +
  theme_grafico() +
  theme(legend.box = "vertical")

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico5.png",
  grafico5,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300,
  device = ragg::agg_png
)

ggsave(
  "outputs/graphs/grafico5.svg",
  grafico5,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  device = svglite::svglite
)

message("Gráfico 5 guardado en outputs/graphs/")
