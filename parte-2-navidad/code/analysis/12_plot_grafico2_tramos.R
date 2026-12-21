# ============================================================
# Gráfico 2. Ocupados por tramo de ingreso laboral
# Author: Daniel Sanchez
# Purpose: Miles de ocupados en cada tramo de ingreso laboral mensual en
#   noviembre de 2025, octubre de 2026 y noviembre de 2026, a nivel
#   nacional. Las barras de error son intervalos de confianza de 95 % con
#   el diseño muestral de la ENEMDU.
# Inputs:  data/final/tramos_ingreso.rds (ocupados por tramo y mes)
# Outputs: outputs/graphs/grafico2.png, outputs/graphs/grafico2.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)

source("../code/functions/tema.R")

colores_mes <- c(
  "Noviembre de 2025" = "grey75",
  "Octubre de 2026" = color_base,
  "Noviembre de 2026" = color_acento
)

# 1. Read inputs ----

tramos_ingreso <- readRDS("data/final/tramos_ingreso.rds")

# 2. Prepare data ----

# Los totales se pasan a miles. El intervalo de 95 % es la estimación más o
# menos 1,96 errores estándar.

tramos_miles <- tramos_ingreso |>
  mutate(
    mes = factor(
      format(fecha, "%Y-%m"),
      levels = c("2025-11", "2026-10", "2026-11"),
      labels = names(colores_mes)
    ),
    miles = ocupados / 1000,
    inferior = (ocupados - 1.96 * ocupados_se) / 1000,
    superior = (ocupados + 1.96 * ocupados_se) / 1000
  )

# 3. Plot ----

# Una barra por mes dentro de cada tramo. La línea punteada separa los tramos
# que quedan por debajo del salario básico unificado de los que lo superan.

grafico2 <- ggplot(tramos_miles, aes(x = tramo, y = miles, fill = mes)) +
  geom_col(position = position_dodge(width = 0.85), width = 0.8) +
  geom_errorbar(
    aes(ymin = inferior, ymax = superior),
    position = position_dodge(width = 0.85),
    width = 0.2,
    colour = "grey25"
  ) +
  geom_vline(xintercept = 3.5, linetype = "dashed", colour = color_gris) +
  annotate(
    "text",
    x = 3.55,
    y = 2350,
    label = "SBU de 2026:\nUSD 482",
    hjust = 0,
    size = 3.4,
    colour = color_gris
  ) +
  scale_fill_manual(values = colores_mes) +
  scale_y_continuous(
    limits = c(0, 2500),
    breaks = seq(0, 2500, 500),
    labels = \(x) numero_es(x, accuracy = 1),
    expand = c(0, 0)
  ) +
  labs(
    x = "Ingreso laboral mensual (USD)",
    y = "Ocupados (miles)",
    fill = NULL
  ) +
  theme_grafico() +
  theme(legend.position = "bottom")

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico2.png",
  grafico2,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/grafico2.svg",
  grafico2,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

message("Gráfico 2 guardado en outputs/graphs/")
