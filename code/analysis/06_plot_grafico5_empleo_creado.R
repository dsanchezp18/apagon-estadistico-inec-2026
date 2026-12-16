# ============================================================
# Gráfico 5. Aporte de cada tipo de empleo al crecimiento del empleo
# Author: Daniel Sanchez
# Purpose: Barras horizontales divergentes con el aporte de cada tipo de
#   empleo al crecimiento del empleo total entre un mes y el mismo mes del
#   año anterior, en puntos porcentuales. Los cuatro aportes suman el
#   crecimiento total, así que el porcentaje no esconde las pérdidas: las
#   ganancias van en azul a la derecha y las pérdidas en rojo a la
#   izquierda. La etiqueta suma el cambio en miles de personas. Para otro
#   periodo se cambia mes_grafico (mayo de 2026 cuando el tabulado de mayo
#   de 2026 esté en data/raw/).
# Inputs:  data/intermediate/enemdu_empleo_sector_creacion.rds
# Outputs: outputs/graphs/grafico5.png, outputs/graphs/grafico5.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(forcats)
library(ggplot2)
library(lubridate)
library(stringr)

source("code/functions/tema.R")

mes_grafico <- ymd("2026-05-01")

meses_completos <- c(
  "enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
  "agosto", "septiembre", "octubre", "noviembre", "diciembre"
)

# 1. Read inputs ----

empleo_creado <- readRDS("data/intermediate/enemdu_empleo_sector_creacion.rds")

# 2. Prepare data ----

# Los tipos de empleo van del que más aportó (arriba) al que más restó
# (abajo). La etiqueta queda fuera de la barra, del lado hacia donde crece.

signo_es <- function(x) if_else(x >= 0, "+", "−")

grafico5_datos <- empleo_creado |>
  filter(fecha == mes_grafico) |>
  mutate(
    valor = aporte_pp,
    sector = fct_reorder(sector, valor),
    signo = if_else(valor >= 0, "gana", "pierde"),
    etiqueta = str_c(
      signo_es(valor), numero_es(abs(valor), accuracy = 0.1), " pp (",
      signo_es(cambio_empleo),
      numero_es(abs(cambio_empleo) / 1000, accuracy = 1), " mil)"
    ),
    ajuste = if_else(valor >= 0, -0.08, 1.08)
  )

colores_signo <- c(gana = color_barra, pierde = color_acento)

periodo_texto <- str_c(
  meses_completos[month(mes_grafico)], " de ", year(mes_grafico) - 1,
  " a ", meses_completos[month(mes_grafico)], " de ", year(mes_grafico)
)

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
    limits = c(-5.5, 6.5),
    breaks = seq(-4, 6, 2),
    labels = \(x) str_replace(numero_es(x, accuracy = 1), "^-", "−"),
    expand = c(0, 0)
  ) +
  labs(
    x = str_c(
      "Aporte al crecimiento del empleo, ", periodo_texto,
      "\n(puntos porcentuales)"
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
