# ============================================================
# Gráfico 5. Empleo adecuado de 2026 frente a los años anteriores
# Author: Daniel Sanchez
# Purpose: Tasa nacional de empleo adecuado de cada mes, con el mes en el
#   eje horizontal. 2026 (enero a noviembre) va en línea continua y los años
#   2021 a 2025 en líneas punteadas, para ver si noviembre de 2026 se sale de
#   lo que suele pasar en ese mes. La serie mensual empieza en 2021. El área
#   gris marca junio a noviembre, los meses que el INEC publicó el 20 de
#   diciembre de 2026. Los meses de 2026 llevan su intervalo de confianza
#   de 95 %, estimado con el diseño muestral.
# Inputs:  data/intermediate/enemdu_tasas_mensuales.rds,
#   data/final/intervalos_2026.rds
# Outputs: outputs/graphs/grafico5.png, outputs/graphs/grafico5.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)

source("../code/functions/tema.R")

anio_actual <- 2026
anios_previos <- 2021:2025
inicio_hueco <- 6
fin_hueco <- 11

# 1. Read inputs ----

tasas_mensuales <- readRDS("data/intermediate/enemdu_tasas_mensuales.rds")
intervalos_2026 <- readRDS("data/final/intervalos_2026.rds")

# 2. Prepare data ----

adecuado <- tasas_mensuales |>
  filter(tasa == "Empleo adecuado") |>
  mutate(anio = year(fecha), mes = month(fecha)) |>
  filter(anio %in% c(anios_previos, anio_actual))

# La etiqueta del último mes va sobre el borde de arriba de su intervalo.

adecuado_actual <- adecuado |>
  filter(anio == anio_actual) |>
  left_join(
    intervalos_2026 |>
      filter(tasa == "Empleo adecuado") |>
      select(fecha, inferior, superior),
    by = join_by(fecha)
  ) |>
  mutate(
    etiqueta = if_else(mes == max(mes), porcentaje_es(valor), NA_character_)
  )

adecuado_previos <- adecuado |>
  filter(anio %in% anios_previos)

# Cada año anterior se nombra al final de su línea, en diciembre.

etiquetas_previos <- adecuado_previos |>
  filter(mes == 12)

# 3. Plot ----

grafico5 <- ggplot(mapping = aes(x = mes, y = valor)) +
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
    label = "Publicados el 20 de diciembre",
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
  ggrepel::geom_text_repel(
    data = etiquetas_previos,
    aes(label = anio),
    colour = color_gris,
    size = 3.4,
    direction = "y",
    hjust = 0,
    nudge_x = 0.25,
    segment.colour = NA
  ) +
  geom_errorbar(
    data = adecuado_actual,
    aes(ymin = inferior, ymax = superior),
    width = 0.2,
    linewidth = 0.5,
    colour = color_acento,
    alpha = 0.5
  ) +
  geom_line(data = adecuado_actual, colour = color_acento, linewidth = 1.1) +
  geom_point(data = adecuado_actual, colour = color_acento, size = 2.4) +
  geom_text(
    data = adecuado_actual,
    aes(y = superior, label = etiqueta),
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
    limits = c(27, 47.5),
    breaks = seq(28, 46, by = 2)
  ) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = "Tasa de empleo adecuado (%)") +
  theme_grafico()

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico5.png",
  grafico5,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico5.svg",
  grafico5,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

message("Gráfico 5 guardado en outputs/graphs/")
