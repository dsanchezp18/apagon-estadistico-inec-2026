# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sanchez
# Purpose: Escribir un JSON por gráfico del artículo para el renderer de
#   Observable Plot de elquantificador.org, que también dibuja los gráficos
#   del PDF de la revista. Los valores salen de las mismas bases que los
#   scripts 11 a 16, que dibujan los gráficos de R. Los colores son los del
#   tema del sitio (static/js/observable/observable-viz.js).
# Inputs:  data/intermediate/enemdu_tasas_mensuales.rds (tasas mensuales),
#   data/final/ (tramos_ingreso, salto_anios, pobreza_semestral y
#   ciudades, en .rds) y outputs/tables/salto_pruebas.csv (errores)
# Outputs: outputs/observable/grafico1.json a grafico6.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(lubridate)
library(purrr)
library(readr)
library(stringr)
library(tibble)
library(tidyr)

source("../code/functions/tema.R")

output_dir <- "outputs/observable"
script_path <- "code/analysis/23_export_observable_json.R"
id_base <- "inec-regalo-o-carbon-2026-grafico"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Colores del tema del sitio: rojo para 2026 o lo destacado, azul para la
# serie principal, gris oscuro para los años anteriores y gris claro de
# contexto

rojo_sitio <- "#A8363D"
azul_sitio <- "#146C94"
gris_sitio <- "#5F6B76"
gris_claro_sitio <- "#C5CDD5"

anio_actual <- 2026
anios_previos <- 2021:2025
z_95 <- qnorm(0.975)

# 1. Read inputs ----

tasas_mensuales <- readRDS("data/intermediate/enemdu_tasas_mensuales.rds")
tramos_ingreso <- readRDS("data/final/tramos_ingreso.rds")
salto_anios <- readRDS("data/final/salto_anios.rds")
pruebas <- read_csv("outputs/tables/salto_pruebas.csv", show_col_types = FALSE)
pobreza_semestral <- readRDS("data/final/pobreza_semestral.rds")$semestral
cambio_ciudad <- readRDS("data/final/ciudades.rds")$cambio

# 2. Gráfico 1: empleo adecuado de 2026 frente a 2021 a 2025 ----

# El eje horizontal es el mes. Plot ordena las categorías de texto en orden
# alfabético, así que cada mes lleva delante tantos espacios de ancho cero
# como su número: se ven igual y quedan de enero a diciembre.

meses_eje <- str_c(strrep("\u200b", 1:12), meses_abreviados)

grafico1_data <-
  tasas_mensuales |>
  filter(
    tasa == "Empleo adecuado",
    year(fecha) %in% c(anios_previos, anio_actual)
  ) |>
  transmute(
    anio = as.character(year(fecha)),
    mes = meses_eje[month(fecha)],
    mes_nombre = str_c(meses_abreviados[month(fecha)], " ", year(fecha)),
    valor
  )

# Los años anteriores van primero y 2026 al final, en el orden de los
# datos, así su línea se dibuja encima de las demás

series_grafico1 <- as.character(c(anios_previos, anio_actual))

# La cifra de noviembre de 2026 va escrita sobre su punto

adecuado_noviembre <-
  grafico1_data |>
  filter(anio == anio_actual, mes == meses_eje[11]) |>
  pull(valor)

grafico1_json <- list(
  id = str_c(id_base, "1"),
  kind = "line",
  config = list(
    x = "mes",
    y = "valor",
    series = "anio",
    x_tip = "mes_nombre",
    y_label = "Tasa de empleo adecuado (%)",
    y_domain = c(29.5, 43),
    y_ticks = seq(30, 42, by = 2),
    palette = set_names(
      as.list(c(rep(gris_sitio, length(anios_previos)), rojo_sitio)),
      series_grafico1
    ),
    line_widths = set_names(
      as.list(c(rep(1.4, length(anios_previos)), 3)),
      series_grafico1
    ),
    line_dashes = set_names(
      as.list(rep("5,4", length(anios_previos))),
      as.character(anios_previos)
    ),
    annotations = list(
      list(
        x = meses_eje[11],
        y = 42.55,
        text = porcentaje_es(adecuado_noviembre),
        anchor = "middle"
      )
    )
  ),
  source_script = script_path,
  data = grafico1_data
)

# 3. Gráfico 2: ocupados por tramo de ingreso laboral ----

# Totales en miles con su intervalo de 95 %, como en
# 12_plot_grafico2_tramos.R

meses_grafico2 <- c(
  "2025-11" = "Noviembre de 2025",
  "2026-10" = "Octubre de 2026",
  "2026-11" = "Noviembre de 2026"
)

grafico2_data <-
  tramos_ingreso |>
  transmute(
    tramo = as.character(tramo),
    mes = unname(meses_grafico2[format(fecha, "%Y-%m")]),
    miles = ocupados / 1000,
    inferior = (ocupados - 1.96 * ocupados_se) / 1000,
    superior = (ocupados + 1.96 * ocupados_se) / 1000
  )

# La línea punteada en 3,5 separa los tramos por debajo del salario básico
# de los que lo superan

grafico2_json <- list(
  id = str_c(id_base, "2"),
  kind = "panel-ci",
  config = list(
    mark = "bar",
    category = "tramo",
    series = "mes",
    value = "miles",
    low = "inferior",
    high = "superior",
    category_order = levels(tramos_ingreso$tramo),
    series_order = unname(meses_grafico2),
    palette = set_names(
      as.list(c(gris_claro_sitio, azul_sitio, rojo_sitio)),
      unname(meses_grafico2)
    ),
    value_domain = c(0, 2500),
    value_ticks = seq(0, 2500, by = 500),
    value_label = "Ocupados",
    value_unit = "mil",
    decimals = 0,
    height = 380,
    category_label = "Ingreso laboral mensual (USD)",
    panels = list(
      list(
        y_label = "Ocupados (miles)",
        dividers = list(list(at = 3.5)),
        annotations = list(
          list(x = 4.02, y = 2330, text = "SBU de 2026:\nUSD 482")
        )
      )
    )
  ),
  source_script = script_path,
  data = grafico2_data
)

# 4. Gráfico 3: cambio de octubre a noviembre por categoría ----

# Cambio en miles de personas. La categoría de empleado tercerizado solo
# existe en 2025 y se deja fuera, como en 13_plot_grafico3_categoria.R. Las
# filas van de mayor a menor cambio en 2026.

grafico3_data <-
  salto_anios$categoria |>
  filter(categoria != 3) |>
  transmute(
    categoria_nombre,
    anio,
    periodo = if_else(anio == anio_actual, "2026", "2021 a 2025"),
    cambio_miles = cambio / 1000,
    etiqueta = str_c(
      if_else(cambio_miles > 0, "+", ""),
      numero_es(cambio_miles, accuracy = 1),
      " mil"
    )
  )

orden_grafico3 <-
  grafico3_data |>
  filter(anio == anio_actual) |>
  arrange(desc(cambio_miles)) |>
  pull(categoria_nombre)

grafico3_json <- list(
  id = str_c(id_base, "3"),
  kind = "dot-range",
  config = list(
    category = "categoria_nombre",
    series = "periodo",
    value = "cambio_miles",
    highlight = "2026",
    history_label = "2021 a 2025",
    category_order = orden_grafico3,
    x_domain = c(-75, 290),
    x_ticks = seq(-50, 200, by = 50),
    x_ticks_compact = c(0, 100, 200),
    x_label = "Cambio de octubre a noviembre (miles de personas)",
    label = "etiqueta",
    label_x = 290,
    tip_fields = list(
      list(field = "categoria_nombre", label = "Categoría"),
      list(field = "anio", label = "Año"),
      list(field = "etiqueta", label = "Cambio")
    )
  ),
  source_script = script_path,
  data = grafico3_data
)

# 5. Gráfico 4: qué cambios del empleo adecuado son significativos ----

# Mismo cálculo que 14_plot_grafico4_pruebas.R: el cambio es la tasa de
# llegada menos la de partida y su error es la raíz de la suma de los dos
# errores al cuadrado. Es significativo si su intervalo no toca el cero.

tasas_pruebas <-
  pruebas |>
  filter(is.na(medida)) |>
  select(periodo, tasa, tasa_se)

comparaciones <- tribble(
  ~comparacion, ~llegada, ~partida,
  "Noviembre de 2025 a\nnoviembre de 2026",
  "Noviembre de 2026", "Noviembre de 2025",
  "Octubre a noviembre\nde 2026",
  "Noviembre de 2026", "Octubre de 2026",
  "Trimestre de septiembre\na noviembre, 2025 a 2026",
  "Septiembre a noviembre de 2026", "Septiembre a noviembre de 2025"
)

nombres_prueba <- c(
  "TRUE" = "Significativo: el intervalo no toca el cero",
  "FALSE" = "No significativo: el intervalo toca el cero"
)

grafico4_data <-
  comparaciones |>
  left_join(tasas_pruebas, by = join_by(llegada == periodo)) |>
  left_join(
    tasas_pruebas,
    by = join_by(partida == periodo),
    suffix = c("_llegada", "_partida")
  ) |>
  mutate(
    cambio = tasa_llegada - tasa_partida,
    cambio_se = sqrt(tasa_se_llegada^2 + tasa_se_partida^2),
    inferior = cambio - z_95 * cambio_se,
    superior = cambio + z_95 * cambio_se,
    prueba = unname(nombres_prueba[as.character(inferior > 0 | superior < 0)]),
    etiqueta = str_c(if_else(cambio > 0, "+", ""), numero_es(cambio), " puntos")
  ) |>
  select(comparacion, prueba, cambio, inferior, superior, etiqueta)

grafico4_json <- list(
  id = str_c(id_base, "4"),
  kind = "panel-ci",
  config = list(
    mark = "bar",
    category = "comparacion",
    series = "prueba",
    value = "cambio",
    low = "inferior",
    high = "superior",
    label = "etiqueta",
    category_order = grafico4_data$comparacion,
    series_order = unname(nombres_prueba),
    palette = set_names(
      as.list(c(rojo_sitio, gris_sitio)),
      unname(nombres_prueba)
    ),
    bar_width = 0.42,
    value_domain = c(-4, 12),
    value_ticks = seq(-4, 12, by = 2),
    value_label = "Cambio",
    value_unit = "puntos",
    decimals = 1,
    height = 380,
    panels = list(
      list(
        y_label = "Cambio de la tasa de empleo adecuado (puntos porcentuales)"
      )
    )
  ),
  source_script = script_path,
  data = grafico4_data
)

# 6. Gráfico 5: pobreza y pobreza extrema por semestre ----

# El eje x muestra el semestre en dos líneas, como en
# 15_plot_grafico5_pobreza.R. La línea punteada separa junio de 2026, el
# único punto que no viene del INEC.

grafico5_data <-
  pobreza_semestral |>
  arrange(indicador, fecha) |>
  transmute(
    semestre = str_c(
      if_else(month(fecha) == 6, "Jun.", "Dic."),
      "\n",
      year(fecha)
    ),
    indicador,
    incidencia,
    inferior,
    superior,
    fuente
  )

semestres <- unique(grafico5_data$semestre)

grafico5_json <- list(
  id = str_c(id_base, "5"),
  kind = "line-ci",
  config = list(
    x = "semestre",
    y = "incidencia",
    low = "inferior",
    high = "superior",
    series = "indicador",
    x_order = semestres,
    value_format = "percent_points",
    y_domain = c(0, 37),
    y_ticks = seq(0, 35, by = 5),
    palette = list("Pobreza" = azul_sitio, "Pobreza extrema" = rojo_sitio),
    marker = list(after = semestres[length(semestres) - 1]),
    panels = list(
      list(
        notes = list(
          list(
            x_index = length(semestres) - 1,
            y = 35,
            label = "Cálculo\npropio",
            anchor = "middle"
          )
        )
      )
    )
  ),
  source_script = script_path,
  data = grafico5_data
)

# 7. Gráfico 6: empleo adecuado en las cinco ciudades grandes ----

# Las cinco ciudades comparten una escala de 0 a 70 %; la posición es el
# valor sobre 70. La cifra menor de cada ciudad termina en su punto y la
# mayor empieza ahí, para que no se monten cuando casi coinciden.

anios_grafico6 <- c(
  "2023" = "Junio a octubre de 2023",
  "2026" = "Junio a octubre de 2026"
)

grafico6_data <-
  cambio_ciudad |>
  select(ciudad_nombre, adecuado_2023, adecuado_2026) |>
  pivot_longer(
    c(adecuado_2023, adecuado_2026),
    names_to = "anio",
    names_prefix = "adecuado_",
    values_to = "adecuado"
  ) |>
  mutate(es_menor = adecuado == min(adecuado), .by = ciudad_nombre) |>
  transmute(
    ciudad_nombre,
    periodo = unname(anios_grafico6[anio]),
    adecuado,
    posicion = round(adecuado / 70, 4),
    etiqueta = porcentaje_es(adecuado),
    lado = if_else(es_menor, "end", "start")
  )

orden_grafico6 <-
  cambio_ciudad |>
  arrange(desc(adecuado_2026)) |>
  pull(ciudad_nombre)

grafico6_json <- list(
  id = str_c(id_base, "6"),
  kind = "dumbbell",
  config = list(
    category = "ciudad_nombre",
    series = "periodo",
    x = "posicion",
    label = "etiqueta",
    label_side = "lado",
    highlight = anios_grafico6[["2026"]],
    link_color = gris_claro_sitio,
    category_order = orden_grafico6,
    series_order = unname(anios_grafico6),
    palette = set_names(
      as.list(c(gris_sitio, rojo_sitio)),
      unname(anios_grafico6)
    ),
    tip_fields = list(
      list(field = "ciudad_nombre", label = "Ciudad"),
      list(field = "periodo", label = "Periodo"),
      list(field = "etiqueta", label = "Empleo adecuado")
    )
  ),
  source_script = script_path,
  data = grafico6_data
)

# 8. Write outputs ----

charts <- list(
  grafico1 = grafico1_json,
  grafico2 = grafico2_json,
  grafico3 = grafico3_json,
  grafico4 = grafico4_json,
  grafico5 = grafico5_json,
  grafico6 = grafico6_json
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
