# ============================================================
# Gráfico 1. Empleo adecuado de 2026 frente a los años anteriores
# Author: Daniel Sanchez
# Purpose: Tasa nacional de empleo adecuado de cada mes, con el mes en el
#   eje horizontal. 2026 (enero a noviembre) va en línea continua y los años
#   2021 a 2025 en líneas punteadas, para ver si noviembre de 2026 se sale de
#   lo que suele pasar en ese mes. La serie mensual empieza en 2021. El área
#   gris marca octubre y noviembre, los meses del salto.
# Inputs:  data/intermediate/enemdu_tasas_mensuales.rds (tasas de la ENEMDU)
# Outputs: outputs/graphs/grafico1.png, outputs/graphs/grafico1.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(ggrepel)
library(lubridate)

source("../code/functions/tema.R")

anio_actual <- 2026
anios_previos <- 2021:2025
inicio_hueco <- 10
fin_hueco <- 11

# 1. Read inputs ----

tasas_mensuales <- readRDS("data/intermediate/enemdu_tasas_mensuales.rds")

# 2. Prepare data ----

adecuado <- tasas_mensuales |>
  filter(tasa == "Empleo adecuado") |>
  mutate(anio = year(fecha), mes = month(fecha)) |>
  filter(anio %in% c(anios_previos, anio_actual))

# De 2026 solo se rotula el último mes publicado, sobre su punto.

adecuado_actual <- adecuado |>
  filter(anio == anio_actual) |>
  mutate(
    etiqueta = if_else(mes == max(mes), porcentaje_es(valor), NA_character_)
  )

adecuado_previos <- adecuado |>
  filter(anio %in% anios_previos)

# Cada año anterior se nombra al final de su línea, en diciembre.

etiquetas_previos <- adecuado_previos |>
  filter(mes == 12)

# 3. Plot ----

# Primero va el área gris de octubre y noviembre, luego los años anteriores
# en gris punteado y al final 2026 encima, en el color de acento. El eje
# horizontal deja espacio después de diciembre para los nombres de los años.

grafico1 <- ggplot(mapping = aes(x = mes, y = valor)) +
  annotate(
    "rect",
    xmin = inicio_hueco - 0.5,
    xmax = fin_hueco + 0.5,
    ymin = -Inf,
    ymax = Inf,
    fill = "grey90"
  ) +
  annotate(
    "text",
    x = (inicio_hueco + fin_hueco) / 2,
    y = Inf,
    label = "Octubre y\nnoviembre",
    lineheight = 0.9,
    vjust = 1.5,
    size = 3.6,
    colour = "grey30"
  ) +
  geom_line(
    data = adecuado_previos,
    aes(group = anio),
    colour = color_gris,
    linewidth = 0.6,
    linetype = "dashed"
  ) +
  geom_text_repel(
    data = etiquetas_previos,
    aes(label = anio),
    colour = color_gris,
    size = 3.4,
    direction = "y",
    hjust = 0,
    nudge_x = 0.25,
    segment.colour = NA
  ) +
  geom_line(data = adecuado_actual, colour = color_acento, linewidth = 1.1) +
  geom_point(data = adecuado_actual, colour = color_acento, size = 2.4) +
  geom_text(
    data = adecuado_actual,
    aes(label = etiqueta),
    colour = color_acento,
    fontface = "bold",
    size = 4,
    vjust = -0.6,
    na.rm = TRUE
  ) +
  annotate(
    "text",
    x = 1,
    y = 41.5,
    label = "2026",
    colour = color_acento,
    fontface = "bold",
    size = 4.2,
    hjust = 0
  ) +
  scale_x_continuous(
    breaks = 1:12,
    labels = meses_abreviados,
    expand = expansion(add = c(0.3, 0.9))
  ) +
  scale_y_continuous(
    labels = \(x) {
      format(x, decimal.mark = ",", trim = TRUE, drop0trailing = TRUE)
    },
    limits = c(29.5, 43),
    breaks = seq(30, 42, by = 2)
  ) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = "Tasa de empleo adecuado (%)") +
  theme_grafico()

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico1.png",
  grafico1,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/grafico1.svg",
  grafico1,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

message("Gráfico 1 guardado en outputs/graphs/")
