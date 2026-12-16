# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sanchez
# Purpose: Escribir un JSON por gráfico del artículo para la versión
#          interactiva (Observable Plot) en elquantificador.org. Los valores
#          salen de los mismos CSV que dibujan los gráficos de R. El
#          Gráfico 2 ya no se publica.
# Inputs:  data/raw/grafico1_enemdu.csv
#          data/raw/grafico3_censos.csv
#          data/raw/grafico4_cronologia.csv
# Outputs: outputs/observable/grafico1.json, grafico3.json y grafico4.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(lubridate)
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
cronologia <- read_csv(
  "data/raw/grafico4_cronologia.csv",
  col_types = cols(
    hito = col_character(),
    inicio = col_date(),
    fin = col_date()
  )
)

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
  mutate(tope = pmax(censo_2010, censo_2022) * 1.35) |>
  pivot_longer(
    cols = c(censo_2010, censo_2022),
    names_to = "censo",
    names_prefix = "censo_",
    values_to = "valor"
  ) |>
  mutate(
    es_menor = valor == min(valor),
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

# 4. Gráfico 4: cronología del apagón ----

# Las etiquetas de fecha son las de 04_plot_grafico4_cronologia.R. Los
# periodos cuentan su último día completo, así que la barra termina un día
# después de la fecha final. Desde junio de 2026 la fecha va a la
# izquierda de la marca, como en el gráfico de R.

grafico4_data <- cronologia |>
  mutate(
    destacado = hito == "Apagón de publicaciones",
    mes_inicio = meses_abreviados[month(inicio)],
    mes_fin = meses_abreviados[month(fin)],
    fecha_inicio = str_c(day(inicio), " ", mes_inicio, " ", year(inicio)),
    fecha_fin = str_c(day(fin), " ", mes_fin, " ", year(fin)),
    fecha_inicio_corta = str_c(day(inicio), " ", mes_inicio),
    etiqueta_fecha = case_when(
      inicio >= fin ~ fecha_inicio,
      year(inicio) == year(fin) ~ str_c(fecha_inicio_corta, " a ", fecha_fin),
      .default = str_c(fecha_inicio, " a ", fecha_fin)
    ),
    fin_barra = if_else(inicio < fin, fin + 1, fin)
  ) |>
  transmute(
    hito,
    inicio = format(inicio),
    fin = format(fin),
    fin_barra = format(fin_barra),
    etiqueta_fecha,
    destacado
  )

grafico4_json <- list(
  id = "apagon-estadistico-inec-2026-grafico4",
  kind = "timeline",
  config = list(
    label = "hito",
    start = "inicio",
    end = "fin",
    end_exclusive = "fin_barra",
    date_label = "etiqueta_fecha",
    highlight = "destacado",
    color = color_base,
    highlight_color = color_acento,
    label_side_after = "2026-06-01",
    x_domain = c("2024-10-15", "2027-01-15"),
    x_ticks = format(
      seq(ymd("2024-11-01"), ymd("2026-11-01"), by = "6 months")
    ),
    x_ticks_compact = c("2024-11-01", "2025-11-01", "2026-11-01"),
    grid = format(seq(ymd("2024-11-01"), ymd("2027-01-01"), by = "3 months"))
  ),
  source_script = script_path,
  data = grafico4_data
)

# 5. Write outputs ----

charts <- list(
  grafico1 = grafico1_json,
  grafico3 = grafico3_json,
  grafico4 = grafico4_json
)

iwalk(
  charts,
  \(chart, name) {
    write_json(
      chart,
      file.path(output_dir, str_c(name, ".json")),
      auto_unbox = TRUE,
      digits = NA,
      pretty = TRUE,
      dataframe = "rows"
    )
  }
)

message("JSON de los gráficos interactivos escritos en ", output_dir)
