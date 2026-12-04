# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Escribir un JSON por gráfico del artículo para la versión
#          interactiva (Observable Plot) en elquantificador.org. Los valores
#          salen de los mismos CSV que dibujan los gráficos de R. El
#          Gráfico 4, la cronología de publicaciones, se queda como imagen
#          y no tiene JSON; el Gráfico 2 ya no se publica.
# Inputs:  data/raw/grafico1_enemdu.csv
#          data/raw/grafico3_censos.csv
# Outputs: outputs/observable/grafico1.json y grafico3.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(purrr)
library(readr)
library(stringr)
library(tidyr)

source("code/functions/tema.R")

output_dir <- "outputs/observable"
script_path <- "code/analysis/05_export_observable_json.R"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Nombres de los dos bloques del Gráfico 1, como en 01_plot_grafico1_enemdu.R

nombres_grupo <- c(
  empleo = "Mercado laboral, mayo de 2026",
  pobreza = "Pobreza por ingresos, diciembre de 2025"
)

# 1. Read inputs ----

enemdu <- read_csv("data/raw/grafico1_enemdu.csv", show_col_types = FALSE)
censos <- read_csv("data/raw/grafico3_censos.csv", show_col_types = FALSE)

# 2. Gráfico 1: mercado laboral y pobreza ----

# El orden del CSV se conserva de arriba hacia abajo dentro de cada bloque

grafico1_data <-
  enemdu |>
  transmute(
    grupo = unname(nombres_grupo[grupo]),
    indicador,
    serie = "Porcentaje",
    valor,
    etiqueta = porcentaje_es(valor)
  )

grafico1_json <- list(
  id = "apagon-estadistico-inec-2026-grafico1",
  kind = "horizontal-bar",
  config = list(
    panel = "grupo",
    panel_order = unname(nombres_grupo),
    category = "indicador",
    series = "serie",
    value = "valor",
    value_format = "percent_points",
    label = "etiqueta",
    x_label = "Porcentaje (%)",
    x_domain = c(0, 65),
    x_ticks = c(0, 20, 40, 60),
    x_ticks_compact = c(0, 30, 60),
    margin_left = 230,
    hide_legend = TRUE,
    palette = list("Porcentaje" = color_barra),
    tip_pointer = "y",
    tip_fields = list(
      list(field = "indicador", label = "Indicador"),
      list(field = "etiqueta", label = "Porcentaje")
    )
  ),
  source_script = script_path,
  data = grafico1_data
)

# 3. Gráfico 3: censos de 2010 y 2022 ----

# Cada fila tiene su propia escala desde cero hasta 1,35 veces el valor
# mayor, como en 03_plot_grafico3_censos.R; x es la posición en esa escala

grafico3_data <-
  censos |>
  mutate(tope = pmax(censo_2010, censo_2022, na.rm = TRUE) * 1.35) |>
  pivot_longer(
    cols = c(censo_2010, censo_2022),
    names_to = "censo",
    names_prefix = "censo_",
    values_to = "valor"
  ) |>
  mutate(
    es_menor = rank(valor) == 1,
    .by = indicador
  ) |>
  transmute(
    indicador,
    censo,
    valor,
    posicion = round(valor / tope, 4),
    etiqueta = str_c(
      str_remove(numero_es(valor, accuracy = 0.1), ",0$"),
      " ",
      unidad
    ),
    lado = if_else(es_menor, "end", "start")
  )

grafico3_json <- list(
  id = "apagon-estadistico-inec-2026-grafico3",
  kind = "dumbbell",
  config = list(
    category = "indicador",
    series = "censo",
    x = "posicion",
    label = "etiqueta",
    label_side = "lado",
    highlight = "2022",
    link_color = color_gris,
    category_order = censos$indicador,
    series_order = c("2010", "2022"),
    palette = list("2010" = color_gris, "2022" = color_acento),
    tip_fields = list(
      list(field = "indicador", label = "Indicador"),
      list(field = "censo", label = "Censo"),
      list(field = "etiqueta", label = "Valor")
    )
  ),
  source_script = script_path,
  data = grafico3_data
)

# 4. Write outputs ----

charts <- list(grafico1 = grafico1_json, grafico3 = grafico3_json)

iwalk(
  charts,
  \(chart, name) write_json(
    chart,
    file.path(output_dir, str_c(name, ".json")),
    auto_unbox = TRUE,
    digits = NA,
    pretty = TRUE,
    dataframe = "rows"
  )
)

message("JSON de los gráficos interactivos escritos en ", output_dir)
