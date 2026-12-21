# ============================================================
# Gráfico 1. Desempleo y empleo adecuado, enero de 2025 a noviembre de 2026
# Author: Daniel Sanchez
# Purpose: Serie mensual nacional de la tasa de desempleo y de la tasa de
#   empleo adecuado, en dos paneles. El tramo de junio a noviembre de 2026,
#   que el INEC publicó de golpe el 20 de diciembre de 2026, va sombreado.
# Inputs:  data/intermediate/enemdu_tasas_mensuales.rds
# Outputs: outputs/graphs/grafico1.png, outputs/graphs/grafico1.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(stringr)

source("../code/functions/tema.R")

inicio_hueco <- ymd("2026-06-01")
fin_hueco <- ymd("2026-11-01")

# 1. Read inputs ----

tasas_mensuales <- readRDS("data/intermediate/enemdu_tasas_mensuales.rds")

# 2. Prepare data ----

# Desempleo arriba y empleo adecuado abajo; cada panel con su propia escala,
# porque uno ronda el 3 % y el otro el 35 %. La etiqueta del último mes va a
# la derecha del punto.

grafico1_datos <- tasas_mensuales |>
  filter(tasa %in% c("Desempleo", "Empleo adecuado")) |>
  mutate(
    tasa = factor(
      tasa,
      levels = c("Desempleo", "Empleo adecuado"),
      labels = c("Tasa de desempleo (%)", "Tasa de empleo adecuado (%)")
    ),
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
  tasa = factor("Tasa de desempleo (%)", levels = levels(grafico1_datos$tasa)),
  texto = "Publicados el\n20 de diciembre"
)

# 3. Plot ----

grafico1 <- ggplot(grafico1_datos, aes(x = fecha, y = valor)) +
  geom_rect(
    data = hueco,
    aes(xmin = inicio, xmax = fin, ymin = -Inf, ymax = Inf),
    inherit.aes = FALSE,
    fill = "grey90"
  ) +
  geom_line(colour = color_barra, linewidth = 0.8) +
  geom_point(aes(colour = nuevo), size = 2.2) +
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
  facet_wrap(vars(tasa), ncol = 1, scales = "free_y") +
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
    expand = expansion(mult = c(0.15, 0.3))
  ) +
  coord_cartesian(clip = "off") +
  labs(x = NULL, y = NULL) +
  theme_grafico() +
  theme(
    panel.spacing.y = unit(0.3, "in"),
    strip.background = element_blank(),
    strip.text = element_text(
      hjust = 0, face = "bold", size = 12, colour = "grey20"
    )
  )

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico1.png",
  grafico1,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico1.svg",
  grafico1,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

message("Gráfico 1 guardado en outputs/graphs/")
