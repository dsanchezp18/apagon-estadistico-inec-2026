# ============================================================
# Gráfico 3. Ocupados que ganan menos que el SBU, 2025 y 2026
# Author: Daniel Sanchez
# Purpose: Porcentaje de ocupados con ingreso laboral menor al salario
#   básico unificado del año, de junio a noviembre, en 2025 y en 2026, a
#   nivel nacional, en líneas: el eje vertical no empieza en cero para que
#   se vea la diferencia entre meses. Las barras de error son intervalos de
#   confianza de 95 % con el diseño muestral de la ENEMDU.
# Inputs:  data/final/ingresos_ocupados.rds
# Outputs: outputs/graphs/grafico3.png, outputs/graphs/grafico3.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)
library(stringr)

source("../code/functions/tema.R")

colores_anio <- c("2025" = color_gris, "2026" = color_acento)

# 1. Read inputs ----

ingresos_ocupados <- readRDS("data/final/ingresos_ocupados.rds")

# 2. Prepare data ----

# El intervalo de 95 % es la estimación más o menos 1,96 errores estándar.

grafico3_datos <- ingresos_ocupados |>
  filter(sector == "Total") |>
  mutate(
    anio = factor(anio),
    mes = factor(meses_abreviados[month(fecha)], levels = meses_abreviados),
    inferior = bajo_sbu - 1.96 * bajo_sbu_se,
    superior = bajo_sbu + 1.96 * bajo_sbu_se,
    etiqueta = if_else(
      mes == "nov",
      str_c(anio, ": ", porcentaje_es(bajo_sbu)),
      NA_character_
    )
  )

# 3. Plot ----

grafico3 <- ggplot(
  grafico3_datos,
  aes(x = mes, y = bajo_sbu, colour = anio, group = anio)
) +
  geom_errorbar(
    aes(ymin = inferior, ymax = superior),
    position = position_dodge(width = 0.3),
    width = 0.12,
    linewidth = 0.4,
    alpha = 0.6
  ) +
  geom_line(position = position_dodge(width = 0.3), linewidth = 0.9) +
  geom_point(position = position_dodge(width = 0.3), size = 2.6) +
  geom_text(
    aes(label = etiqueta),
    position = position_dodge(width = 0.3),
    hjust = -0.15,
    size = 3.8,
    fontface = "bold",
    na.rm = TRUE,
    show.legend = FALSE
  ) +
  scale_colour_manual(values = colores_anio) +
  scale_x_discrete(expand = expansion(add = c(0.4, 1.2))) +
  scale_y_continuous(
    limits = c(44, 64),
    breaks = seq(44, 64, 4),
    labels = \(x) numero_es(x, accuracy = 1)
  ) +
  labs(
    x = NULL,
    y = "Ocupados que ganan menos que el SBU (%)",
    colour = NULL
  ) +
  theme_grafico() +
  theme(legend.position = "bottom")

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico3.png",
  grafico3,
  device = ragg::agg_png,
  width = lienzo_ancho, height = lienzo_alto, units = "in", dpi = 300
)

ggsave(
  "outputs/graphs/grafico3.svg",
  grafico3,
  device = svglite::svglite,
  width = lienzo_ancho, height = lienzo_alto, units = "in"
)

message("Gráfico 3 guardado en outputs/graphs/")
