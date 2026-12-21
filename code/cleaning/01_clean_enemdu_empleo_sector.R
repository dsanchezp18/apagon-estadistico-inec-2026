# ============================================================
# Limpieza del empleo por sector (ENEMDU, tabulados del INEC)
# Author: Daniel Sanchez
# Purpose: Calcular, para cada mes publicado, cuántos empleos ganó o perdió
#   cada tipo de empleo (formal, informal, servicio doméstico, no
#   clasificado) frente al mismo mes del año anterior, en personas y en
#   porcentaje. Cuando el INEC publique un tabulado nuevo, se copia a
#   data/raw/ y se cambia input_path.
# Inputs:  data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx
#   (hojas "1. Poblaciones" y "4. Sectorización del Empleo")
# Outputs: data/intermediate/enemdu_empleo_sector_creacion.rds
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readxl)
library(stringr)
library(tidyr)

input_path <- "data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx"

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

meses_inec <- c(
  "ene", "feb", "mar", "abr", "may", "jun",
  "jul", "ago", "sep", "oct", "nov", "dic"
)

# 1. Read inputs ----

# Hoja 1: nivel de empleo nacional de cada periodo (personas).

total_raw <- suppressMessages(read_xlsx(
  input_path,
  sheet = "1. Poblaciones",
  range = cell_rows(c(2, NA)),
  col_names = FALSE,
  col_types = "text"
)) |>
  select(periodo = 2, indicador = 3, total = 4)

# Hoja 4: participación de cada sector en el empleo nacional. La fila 2 trae
# los periodos y las filas 3 a 6 los cuatro sectores del bloque Nacional.

sector_raw <- suppressMessages(read_xlsx(
  input_path,
  sheet = "4. Sectorización del Empleo",
  range = cell_rows(2:6),
  col_names = FALSE,
  col_types = "text"
))

# 2. Prepare data ----

# El INEC escribe los periodos como texto ("may-25") o, en los años viejos de
# la hoja 4, como fecha de Excel (por ejemplo, 42430). Ambos se convierten al
# primer día del mes.

encabezados <- tibble(
  col = 3:ncol(sector_raw),
  periodo = unlist(sector_raw[1, 3:ncol(sector_raw)])
) |>
  mutate(
    serial = suppressWarnings(as.numeric(periodo)),
    mes_texto = match(str_sub(periodo, 1, 3), meses_inec),
    fecha = case_when(
      !is.na(serial) ~ floor_date(as.Date(serial, origin = "1899-12-30"), "month"),
      !is.na(mes_texto) ~ make_date(
        2000L + as.integer(str_sub(periodo, 5, 6)),
        mes_texto
      )
    )
  ) |>
  filter(!is.na(fecha)) |>
  select(col, fecha)

empleo_total <- total_raw |>
  filter(indicador == "Empleo", str_detect(periodo, "^[a-z]{3}-[0-9]{2}$")) |>
  transmute(
    fecha = make_date(
      2000L + as.integer(str_sub(periodo, 5, 6)),
      match(str_sub(periodo, 1, 3), meses_inec)
    ),
    empleo_total = as.numeric(total)
  )

nombres_sector <- tibble(
  sector_inec = c(
    "Sector Formal", "Sector Informal", "Empleo Doméstico",
    "No Clasificados por Sector"
  ),
  sector = c("Formal", "Informal", "Servicio doméstico", "No clasificado")
)

# El empleo de cada sector es su participación por el empleo total del mismo
# mes. Un guion en la hoja significa que ese periodo no tiene dato.

empleo_sector <- sector_raw |>
  slice(2:5) |>
  select(sector_inec = 2, all_of(paste0("...", encabezados$col))) |>
  pivot_longer(
    -sector_inec,
    names_to = "col",
    names_transform = \(x) as.integer(str_remove(x, "\\.\\.\\.")),
    values_to = "participacion_empleo"
  ) |>
  left_join(encabezados, by = join_by(col)) |>
  inner_join(empleo_total, by = join_by(fecha)) |>
  left_join(nombres_sector, by = join_by(sector_inec)) |>
  mutate(
    empleo = as.numeric(na_if(participacion_empleo, "-")) * empleo_total
  ) |>
  select(fecha, sector, empleo, empleo_total)

# 3. Calculate estimates ----

# Cada mes se compara con el mismo mes del año anterior. El cambio porcentual
# es el de cada tipo de empleo frente a su propio nivel; el aporte se mide en
# puntos del empleo total del año anterior, así que los cuatro aportes suman
# el crecimiento del empleo total.

empleo_anterior <- empleo_sector |>
  transmute(
    fecha = fecha + years(1),
    sector,
    empleo_anterior = empleo,
    empleo_total_anterior = empleo_total
  )

empleo_creado <- empleo_sector |>
  inner_join(empleo_anterior, by = join_by(fecha, sector)) |>
  mutate(
    cambio_empleo = empleo - empleo_anterior,
    cambio_pct = 100 * cambio_empleo / empleo_anterior,
    aporte_pp = 100 * cambio_empleo / empleo_total_anterior,
    cambio_total = sum(cambio_empleo),
    crecimiento_total_pct = sum(aporte_pp),
    .by = fecha
  ) |>
  arrange(fecha, sector) |>
  select(
    fecha, sector, empleo_anterior, empleo, cambio_empleo, cambio_pct,
    aporte_pp, cambio_total, crecimiento_total_pct
  )

# 4. Write outputs ----

saveRDS(empleo_creado, "data/intermediate/enemdu_empleo_sector_creacion.rds")

message("Empleo por sector guardado en data/intermediate/")
