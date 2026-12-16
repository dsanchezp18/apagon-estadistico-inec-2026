# ============================================================
# Limpieza del empleo por sector (ENEMDU, tabulados del INEC)
# Author: Daniel Sanchez
# Purpose: Calcular, para cada diciembre, cuántos empleos creó o perdió cada
#   tipo de empleo (formal, informal, servicio doméstico, no clasificado) y
#   qué porcentaje de los empleos creados le corresponde. Cuando el INEC
#   publique un tabulado nuevo, se copia a data/raw/ y se cambia input_path.
# Inputs:  data/raw/202603_Tabulados_Mercado_Laboral_EXCEL.xlsx
#   (hojas "1. Poblaciones" y "4. Sectorización del Empleo")
# Outputs: data/intermediate/enemdu_empleo_sector_creacion.rds
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readxl)
library(stringr)
library(tidyr)

input_path <- "data/raw/202603_Tabulados_Mercado_Laboral_EXCEL.xlsx"

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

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

# El INEC guarda algunos encabezados como fecha de Excel (por ejemplo, 42430)
# y otros como texto ("dic-25"). Ambos se convierten a un año de diciembre.

encabezados <- tibble(
  col = 3:ncol(sector_raw),
  periodo = unlist(sector_raw[1, 3:ncol(sector_raw)])
) |>
  mutate(
    serial = suppressWarnings(as.numeric(periodo)),
    fecha = as.Date(serial, origin = "1899-12-30"),
    anio = case_when(
      str_detect(periodo, "^dic-[0-9]{2}$") ~
        2000L + as.integer(str_sub(periodo, 5, 6)),
      month(fecha) == 12 ~ year(fecha)
    )
  ) |>
  filter(!is.na(anio)) |>
  select(col, anio)

empleo_total <- total_raw |>
  filter(indicador == "Empleo", str_detect(periodo, "^dic-[0-9]{2}$")) |>
  transmute(
    anio = 2000L + as.integer(str_sub(periodo, 5, 6)),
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
# diciembre. Un guion en la hoja significa que ese periodo no tiene dato.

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
  left_join(empleo_total, by = join_by(anio)) |>
  left_join(nombres_sector, by = join_by(sector_inec)) |>
  mutate(
    empleo = as.numeric(na_if(participacion_empleo, "-")) * empleo_total
  )

# 3. Calculate estimates ----

# Cambio de diciembre contra diciembre. El aporte al crecimiento se mide en
# puntos del empleo total del diciembre anterior, así que los cuatro aportes
# suman el crecimiento total. La participación en los empleos creados reparte
# 100 % entre los sectores que ganaron empleo en el año; los que perdieron
# empleo quedan en 0.

empleo_creado <- empleo_sector |>
  arrange(sector, anio) |>
  mutate(
    cambio_empleo = empleo - lag(empleo),
    aporte_pp = 100 * cambio_empleo / lag(empleo_total),
    .by = sector
  ) |>
  mutate(
    empleo_creado = pmax(cambio_empleo, 0),
    participacion_creacion = empleo_creado / sum(empleo_creado),
    crecimiento_total_pp = sum(aporte_pp),
    .by = anio
  ) |>
  filter(!is.na(cambio_empleo)) |>
  select(
    anio, sector, empleo, cambio_empleo, aporte_pp,
    participacion_creacion, crecimiento_total_pp
  )

# 4. Write outputs ----

saveRDS(empleo_creado, "data/intermediate/enemdu_empleo_sector_creacion.rds")

message("Empleo por sector guardado en data/intermediate/")
