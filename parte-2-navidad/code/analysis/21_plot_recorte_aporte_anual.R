# ============================================================
# Recorte. Aporte de cada sector al crecimiento del empleo, 2008 a 2026
# Author: Daniel Sanchez
# Purpose: Barras apiladas con el aporte de cada sector (formal, informal,
#   servicio doméstico y no clasificado) al crecimiento interanual del
#   empleo en diciembre de cada año desde 2008, y en noviembre de 2026, el
#   último mes publicado. Un punto marca el crecimiento total. Sigue el
#   boceto de Amanda Palma para El Quantificador, que usa la misma tabla.
#   Salió del artículo y se guarda para una nota posterior.
# Inputs:  data/intermediate/enemdu_aporte_anual.rds (aporte por sector)
# Outputs: outputs/graphs/recorte_aporte_anual.png y .svg;
#   tabla en outputs/tables/aporte_anual.csv
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(readr)

source("../code/functions/tema.R")

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

# Los mismos colores del recorte de empleo por sector en 2026, para que los
# dos se lean igual.

colores_sector <- c(
  "Formal" = color_barra,
  "Informal" = color_acento,
  "Servicio doméstico" = "#9FB8CC",
  "No clasificado" = color_gris
)

# 1. Read inputs ----

aporte_anual <- readRDS("data/intermediate/enemdu_aporte_anual.rds")

# 2. Prepare data ----

# Cada barra es un año. La última es noviembre de 2026 frente a noviembre de
# 2025, porque diciembre todavía no se publica.

aporte_datos <- aporte_anual |>
  mutate(
    sector = factor(sector, levels = names(colores_sector)),
    periodo = if_else(
      month(fecha) == 12,
      as.character(year(fecha)),
      "Nov.\n2026"
    ),
    periodo = factor(periodo, levels = unique(periodo))
  )

totales <- aporte_datos |>
  distinct(periodo, crecimiento_pct)

# La etiqueta del último total va debajo de la barra, para no taparla. El
# piso es la suma de los aportes negativos de ese periodo.

total_ultimo <- aporte_datos |>
  filter(periodo == last(levels(periodo))) |>
  summarise(
    crecimiento_pct = first(crecimiento_pct),
    piso = sum(pmin(aporte_pp, 0), na.rm = FALSE),
    .by = periodo
  ) |>
  mutate(etiqueta = porcentaje_es(crecimiento_pct))

# 3. Plot ----

# La última barra, noviembre de 2026, va sobre fondo gris.

recorte_aporte_anual <- ggplot(aporte_datos, aes(x = periodo, y = aporte_pp)) +
  annotate(
    "rect",
    xmin = nlevels(aporte_datos$periodo) - 0.5,
    xmax = Inf,
    ymin = -Inf,
    ymax = Inf,
    fill = "grey92"
  ) +
  geom_hline(yintercept = 0, colour = "grey40", linewidth = 0.4) +
  geom_col(aes(fill = sector), width = 0.7) +
  geom_point(
    data = totales,
    aes(y = crecimiento_pct),
    size = 2.4,
    colour = "grey10"
  ) +
  geom_label(
    data = total_ultimo,
    aes(y = piso, label = etiqueta),
    vjust = 1.3,
    size = 3.4,
    colour = "grey10",
    fill = "white",
    linewidth = 0,
    label.padding = unit(0.12, "lines")
  ) +
  scale_fill_manual(values = colores_sector) +
  scale_y_continuous(
    labels = \(x) numero_es(x, accuracy = 1),
    breaks = seq(-6, 8, 2),
    expand = expansion(mult = c(0.08, 0.08))
  ) +
  labs(
    x = NULL,
    y = "Aporte al crecimiento interanual del empleo (puntos)",
    fill = NULL
  ) +
  theme_grafico() +
  theme(
    legend.position = "bottom",
    axis.text.x = element_text(angle = 0, hjust = 0.5, size = 9)
  )

# 4. Write outputs ----

ggsave(
  "outputs/graphs/recorte_aporte_anual.png",
  recorte_aporte_anual,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/recorte_aporte_anual.svg",
  recorte_aporte_anual,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

write_csv(aporte_anual, "outputs/tables/aporte_anual.csv")

message("Recorte del aporte anual guardado en outputs/graphs/")
