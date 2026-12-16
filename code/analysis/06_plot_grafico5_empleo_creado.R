# ============================================================
# Gráfico 5. Cambio del empleo por tipo de empleo
# Author: Daniel Sanchez
# Purpose: Barras horizontales divergentes con el cambio en el número de
#   empleos de cada tipo de empleo entre dos diciembres. Las ganancias van
#   en azul a la derecha y las pérdidas en rojo a la izquierda, para que se
#   vea a la vez el empleo formal creado y el informal perdido. Para otro
#   año, se cambia anio_grafico (por ejemplo, 2026 cuando el INEC publique
#   diciembre de 2026).
# Inputs:  data/intermediate/enemdu_empleo_sector_creacion.rds
# Outputs: outputs/graphs/grafico5.png, outputs/graphs/grafico5.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(ggplot2)
library(stringr)

source("code/functions/tema.R")

anio_grafico <- 2025

# 1. Read inputs ----

empleo_creado <- readRDS("data/intermediate/enemdu_empleo_sector_creacion.rds")

# 2. Prepare data ----

# El cambio va en miles de personas. Los tipos de empleo van del que más
# ganó (arriba) al que más perdió (abajo); la etiqueta queda fuera de la
# barra, del lado hacia donde crece.

grafico5_datos <- empleo_creado |>
  filter(anio == anio_grafico) |>
  mutate(
    valor = cambio_empleo / 1000,
    sector = fct_reorder(sector, valor),
    signo = if_else(valor >= 0, "gana", "pierde"),
    etiqueta = str_c(
      if_else(valor >= 0, "+", "−"),
      numero_es(abs(valor), accuracy = 1),
      " mil"
    ),
    ajuste = if_else(valor >= 0, -0.15, 1.15)
  )

colores_signo <- c(gana = color_barra, pierde = color_acento)

# 3. Plot ----

grafico5 <- ggplot(grafico5_datos, aes(x = valor, y = sector)) +
  geom_col(aes(fill = signo), width = 0.65) +
  geom_vline(xintercept = 0, colour = "grey40", linewidth = 0.5) +
  geom_text(
    aes(label = etiqueta, hjust = ajuste),
    size = 4.2,
    colour = "grey20"
  ) +
  scale_fill_manual(values = colores_signo) +
  scale_x_continuous(
    limits = c(-500, 420),
    breaks = seq(-400, 400, 200),
    labels = \(x) str_replace(numero_es(x, accuracy = 1), "^-", "−"),
    expand = c(0, 0)
  ) +
  labs(
    x = str_c(
      "Cambio en el empleo, dic. ", anio_grafico - 1,
      " a dic. ", anio_grafico, " (miles de personas)"
    ),
    y = NULL
  ) +
  theme_grafico() +
  theme(
    axis.line.y = element_blank(),
    axis.ticks.y = element_blank()
  )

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
