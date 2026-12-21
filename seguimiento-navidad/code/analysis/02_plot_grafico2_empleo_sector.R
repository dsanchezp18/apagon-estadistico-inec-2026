# ============================================================
# Gráfico 2. Cambio interanual del empleo por sector, 2026
# Author: Daniel Sanchez
# Purpose: Barras apiladas con el aporte de cada sector (formal, informal,
#   servicio doméstico y no clasificado) al crecimiento del empleo total
#   frente al mismo mes del año anterior, de enero a noviembre de 2026, a
#   nivel nacional. Un punto marca el crecimiento total de cada mes. Los
#   meses publicados el 20 de diciembre van sombreados.
# Inputs:  data/intermediate/enemdu_empleo_sector.rds
# Outputs: outputs/graphs/grafico2.png, outputs/graphs/grafico2.svg,
#   outputs/tables/empleo_sector_2026.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(readr)

source("../code/functions/tema.R")

inicio_grafico <- ymd("2026-01-01")
inicio_hueco <- ymd("2026-06-01")

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# Un color por sector: el informal en el color de acento, porque es el que
# mueve el total.

colores_sector <- c(
  "Formal" = color_barra,
  "Informal" = color_acento,
  "Servicio doméstico" = "#9FB8CC",
  "No clasificado" = color_gris
)

# 1. Read inputs ----

empleo_sector <- readRDS("data/intermediate/enemdu_empleo_sector.rds")

# 2. Prepare data ----

# El mes va como número (1 a 11) para poder sombrear desde junio.

grafico2_datos <- empleo_sector |>
  filter(fecha >= inicio_grafico) |>
  mutate(
    sector = factor(sector, levels = names(colores_sector)),
    mes = month(fecha)
  )

totales <- grafico2_datos |>
  distinct(fecha, mes, crecimiento_pct) |>
  mutate(
    etiqueta = porcentaje_es(crecimiento_pct),
    ajuste = if_else(crecimiento_pct < 0, 1.5, -0.6)
  )

# 3. Plot ----

grafico2 <- ggplot(grafico2_datos, aes(x = mes, y = aporte_pp)) +
  annotate(
    "rect",
    xmin = month(inicio_hueco) - 0.5, xmax = Inf,
    ymin = -Inf, ymax = Inf,
    fill = "grey92"
  ) +
  annotate(
    "text",
    x = month(inicio_hueco) + 2.5, y = Inf, vjust = 1.4,
    label = "Publicados el 20 de diciembre",
    size = 3.6, colour = "grey30"
  ) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.4) +
  geom_col(aes(fill = sector), width = 0.7) +
  geom_point(
    data = totales,
    aes(y = crecimiento_pct),
    size = 2.6,
    colour = "grey10"
  ) +
  geom_label(
    data = totales,
    aes(y = crecimiento_pct, label = etiqueta, vjust = ajuste),
    size = 3.4,
    colour = "grey10",
    fill = "white",
    label.size = 0,
    label.padding = unit(0.12, "lines")
  ) +
  scale_fill_manual(values = colores_sector) +
  scale_x_continuous(
    breaks = 1:11,
    labels = meses_abreviados[1:11],
    expand = expansion(add = 0.3)
  ) +
  scale_y_continuous(
    labels = \(x) numero_es(x, accuracy = 1),
    breaks = seq(-6, 8, 2),
    expand = expansion(mult = c(0.08, 0.12))
  ) +
  labs(
    x = NULL,
    y = "Aporte al crecimiento interanual del empleo (puntos)",
    fill = NULL
  ) +
  theme_grafico() +
  theme(legend.position = "bottom")

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico2.png",
  grafico2,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico2.svg",
  grafico2,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

write_csv(empleo_sector, "outputs/tables/empleo_sector_2026.csv")

message("Gráfico 2 guardado en outputs/graphs/")
