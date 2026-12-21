# ============================================================
# Recorte. Desempleo, enero de 2025 a noviembre de 2026
# Author: Daniel Sanchez
# Purpose: Serie mensual nacional de la tasa de desempleo. El tramo de
#   junio a noviembre de 2026, que el INEC publicó de golpe el 20 de
#   diciembre de 2026, va sombreado. Salió del artículo y se guarda para una
#   nota posterior.
# Inputs:  data/intermediate/enemdu_tasas_mensuales.rds (tasas de la ENEMDU)
# Outputs: outputs/graphs/recorte_desempleo.png y recorte_desempleo.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(stringr)

source("../code/functions/tema.R")

inicio_serie <- ymd("2025-01-01")
inicio_hueco <- ymd("2026-06-01")
fin_hueco <- ymd("2026-11-01")

# 1. Read inputs ----

tasas_mensuales <- readRDS("data/intermediate/enemdu_tasas_mensuales.rds")

# 2. Prepare data ----

# Los meses publicados el 20 de diciembre se marcan como nuevos. La etiqueta
# del último mes va a la derecha del punto.

desempleo_datos <- tasas_mensuales |>
  filter(tasa == "Desempleo", fecha >= inicio_serie) |>
  mutate(
    nuevo = fecha >= inicio_hueco,
    etiqueta = if_else(fecha == fin_hueco, porcentaje_es(valor), NA_character_)
  )

# El sombreado cubre medio mes antes de junio y medio mes después de
# noviembre, para que los puntos de los extremos queden adentro.

hueco <- tibble(
  inicio = inicio_hueco - days(15),
  fin = fin_hueco + days(15)
)

etiqueta_hueco <- tibble(
  fecha = inicio_hueco + days(76),
  texto = "Publicados el\n20 de diciembre"
)

# 3. Plot ----

# Una sola línea; los puntos de los meses nuevos van en el color de acento.

recorte_desempleo <- ggplot(desempleo_datos, aes(x = fecha, y = valor)) +
  geom_rect(
    data = hueco,
    aes(xmin = inicio, xmax = fin, ymin = -Inf, ymax = Inf),
    inherit.aes = FALSE,
    fill = "grey90"
  ) +
  geom_line(colour = color_barra, linewidth = 0.8) +
  geom_point(aes(colour = nuevo), size = 2.4) +
  geom_text(
    aes(label = etiqueta),
    hjust = -0.25,
    size = 4,
    colour = "grey20",
    na.rm = TRUE
  ) +
  geom_text(
    data = etiqueta_hueco,
    aes(label = texto),
    vjust = 1.3,
    y = Inf,
    size = 3.6,
    colour = "grey30",
    lineheight = 0.9
  ) +
  scale_colour_manual(
    values = c("FALSE" = color_barra, "TRUE" = color_acento)
  ) +
  scale_x_date(
    breaks = seq(ymd("2025-01-01"), ymd("2026-10-01"), by = "3 months"),
    labels = \(x) str_c(meses_abreviados[month(x)], "\n", year(x)),
    expand = expansion(mult = c(0.02, 0.02))
  ) +
  scale_y_continuous(
    labels = \(x) {
      format(x, decimal.mark = ",", trim = TRUE, drop0trailing = TRUE)
    },
    limits = c(1.8, 4.4),
    breaks = seq(2, 4, by = 0.5)
  ) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = "Tasa de desempleo (%)") +
  theme_grafico()

# 4. Write outputs ----

ggsave(
  "outputs/graphs/recorte_desempleo.png",
  recorte_desempleo,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/recorte_desempleo.svg",
  recorte_desempleo,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

message("Recorte de desempleo guardado en outputs/graphs/")
