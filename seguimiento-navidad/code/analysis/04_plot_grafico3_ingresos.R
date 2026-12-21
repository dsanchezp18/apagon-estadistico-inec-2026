# ============================================================
# Gráfico 3. Ocupados que ganan menos que el SBU, 2025 y 2026
# Author: Daniel Sanchez
# Purpose: Porcentaje de ocupados con ingreso laboral menor al salario
#   básico unificado del año, de junio a noviembre, en 2025 y en 2026, a
#   nivel nacional. Las barras de error son intervalos de confianza de 95 %
#   con el diseño muestral de la ENEMDU.
# Inputs:  data/final/ingresos_ocupados.rds
# Outputs: outputs/graphs/grafico3.png, outputs/graphs/grafico3.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(lubridate)

source("../code/functions/tema.R")

colores_anio <- c("2025" = color_base, "2026" = color_barra)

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
    etiqueta = porcentaje_es(bajo_sbu)
  )

# 3. Plot ----

grafico3 <- ggplot(grafico3_datos, aes(x = mes, y = bajo_sbu, fill = anio)) +
  geom_col(position = position_dodge(width = 0.8), width = 0.75) +
  geom_errorbar(
    aes(ymin = inferior, ymax = superior),
    position = position_dodge(width = 0.8),
    width = 0.2,
    colour = "grey25"
  ) +
  geom_text(
    aes(y = superior, label = etiqueta),
    position = position_dodge(width = 0.8),
    vjust = -0.6,
    size = 3.3,
    colour = "grey20"
  ) +
  scale_fill_manual(values = colores_anio) +
  scale_y_continuous(
    limits = c(0, 70),
    breaks = seq(0, 60, 20),
    labels = \(x) numero_es(x, accuracy = 1),
    expand = c(0, 0)
  ) +
  labs(
    x = NULL,
    y = "Ocupados que ganan menos que el SBU (%)",
    fill = NULL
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
