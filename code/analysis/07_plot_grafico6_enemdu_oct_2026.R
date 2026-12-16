# ============================================================
# Gráfico 6. Mercado laboral, octubre contra mayo de 2026
# Author: Daniel Sanchez
# Purpose: Barras horizontales con desempleo, subempleo, empleo adecuado e
#          informalidad, nacional, en el estilo del gráfico 1. Cada indicador
#          tiene dos barras: mayo y octubre de 2026.
# Inputs:  data/intermediate/enemdu_oct_2026.rds
# Outputs: outputs/graphs/grafico6.png, outputs/graphs/grafico6.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(ggplot2)

source("code/functions/tema.R")

# 1. Read inputs ----

enemdu_oct <- readRDS("data/intermediate/enemdu_oct_2026.rds")

# 2. Prepare data ----

# El primer indicador queda arriba y, dentro de cada uno, mayo sobre octubre

enemdu_oct <- enemdu_oct |>
  mutate(
    indicador = fct_rev(indicador),
    periodo = factor(
      periodo,
      levels = c("may-26", "oct-26"),
      labels = c("Mayo de 2026", "Octubre de 2026")
    ),
    etiqueta = porcentaje_es(valor)
  )

# 3. Plot ----

grafico6 <- ggplot(enemdu_oct, aes(x = valor, y = indicador, fill = periodo)) +
  geom_col(position = position_dodge2(reverse = TRUE), width = 0.75) +
  geom_text(
    aes(label = etiqueta),
    position = position_dodge2(width = 0.75, reverse = TRUE),
    hjust = -0.15,
    size = 3.8,
    colour = "grey20"
  ) +
  scale_fill_manual(
    values = c("Mayo de 2026" = color_base, "Octubre de 2026" = color_barra)
  ) +
  scale_x_continuous(
    limits = c(0, 65),
    breaks = seq(0, 60, 20),
    expand = c(0, 0)
  ) +
  labs(x = "Porcentaje (%)", y = NULL, fill = NULL) +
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
