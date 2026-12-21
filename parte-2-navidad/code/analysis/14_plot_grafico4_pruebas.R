# ============================================================
# Gráfico 4. Qué cambios del empleo adecuado son significativos
# Author: Daniel Sanchez
# Purpose: Cambio de la tasa nacional de empleo adecuado en tres
#   comparaciones, con su intervalo de 95 %: noviembre de 2025 a noviembre
#   de 2026 (la que destaca la nota del INEC), octubre a noviembre de 2026 y
#   el trimestre móvil de septiembre a noviembre frente a 2025. Sigue la
#   prueba del INEC: el error de una diferencia entre dos muestras es la raíz
#   de la suma de sus varianzas, y el cambio es significativo si su
#   intervalo no toca el cero.
# Inputs:  outputs/tables/salto_pruebas.csv (tasas y errores por periodo)
# Outputs: outputs/graphs/grafico4.png, outputs/graphs/grafico4.svg
# ============================================================

# 0. Setup ----

library(dplyr)
library(ggplot2)
library(readr)
library(tibble)

source("../code/functions/tema.R")

z_95 <- qnorm(0.975)

# 1. Read inputs ----

pruebas <- read_csv("outputs/tables/salto_pruebas.csv", show_col_types = FALSE)

# 2. Prepare data ----

# Las filas sin medida traen la tasa nacional de cada periodo con su error
# estándar; las demás son la serie mensual oficial y la de peso fijo.

tasas <- pruebas |>
  filter(is.na(medida)) |>
  select(periodo, tasa, tasa_se)

# Cada comparación pone el periodo de llegada y el de partida.

comparaciones <- tribble(
  ~comparacion, ~llegada, ~partida,
  "Noviembre de 2025 a\nnoviembre de 2026",
  "Noviembre de 2026", "Noviembre de 2025",
  "Octubre a noviembre\nde 2026",
  "Noviembre de 2026", "Octubre de 2026",
  "Trimestre de septiembre\na noviembre, 2025 a 2026",
  "Septiembre a noviembre de 2026", "Septiembre a noviembre de 2025"
)

# El cambio es la tasa de llegada menos la de partida, y su error estándar
# es la raíz de la suma de los dos errores al cuadrado.

cambios <- comparaciones |>
  left_join(tasas, by = join_by(llegada == periodo)) |>
  left_join(
    tasas,
    by = join_by(partida == periodo),
    suffix = c("_llegada", "_partida")
  ) |>
  mutate(
    cambio = tasa_llegada - tasa_partida,
    cambio_se = sqrt(tasa_se_llegada^2 + tasa_se_partida^2),
    inferior = cambio - z_95 * cambio_se,
    superior = cambio + z_95 * cambio_se,
    significativo = inferior > 0 | superior < 0,
    comparacion = factor(comparacion, levels = rev(comparacion)),
    etiqueta = paste0(
      if_else(cambio > 0, "+", ""),
      numero_es(cambio),
      " puntos"
    )
  )

# 3. Plot ----

# Cada comparación es un punto con su intervalo. El color dice si el
# intervalo toca el cero.

grafico4 <- ggplot(cambios, aes(x = cambio, y = comparacion)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey40") +
  geom_errorbar(
    aes(xmin = inferior, xmax = superior, colour = significativo),
    orientation = "y",
    width = 0.18,
    linewidth = 0.9
  ) +
  geom_point(aes(colour = significativo), size = 3.4) +
  geom_text(
    aes(label = etiqueta, colour = significativo),
    vjust = -1.3,
    size = 4,
    fontface = "bold"
  ) +
  scale_colour_manual(
    values = c("TRUE" = color_acento, "FALSE" = color_gris),
    labels = c(
      "TRUE" = "Significativo: el intervalo no toca el cero",
      "FALSE" = "No significativo: el intervalo toca el cero"
    ),
    breaks = c("TRUE", "FALSE"),
    name = NULL
  ) +
  scale_x_continuous(
    labels = \(x) {
      format(x, decimal.mark = ",", trim = TRUE, drop0trailing = TRUE)
    },
    breaks = seq(-4, 12, by = 2)
  ) +
  labs(
    x = "Cambio de la tasa de empleo adecuado (puntos porcentuales)",
    y = NULL
  ) +
  theme_grafico()

# 4. Write outputs ----

ggsave(
  "outputs/graphs/grafico4.png",
  grafico4,
  device = ragg::agg_png,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in",
  dpi = 300
)

ggsave(
  "outputs/graphs/grafico4.svg",
  grafico4,
  device = svglite::svglite,
  width = lienzo_ancho,
  height = lienzo_alto,
  units = "in"
)

message("Gráfico 4 guardado en outputs/graphs/")
