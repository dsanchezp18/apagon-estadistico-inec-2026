# ============================================================
# Limpieza del tabulado de mercado laboral de noviembre de 2026
# Author: Daniel Sanchez
# Purpose: Sacar del tabulado del INEC cuatro bases nacionales.
#   1. Las tasas mensuales de desempleo, empleo adecuado, subempleo y
#      participación desde enero de 2021, cuando la ENEMDU pasó a ser
#      mensual (hoja "2. Tasas"). De aquí sale el gráfico 1.
#   2. El empleo de cada sector (formal, informal, servicio doméstico y no
#      clasificado) desde enero de 2025 y su cambio frente al mismo mes del
#      año anterior, en personas y en puntos del empleo total (hojas "1.
#      Poblaciones" y "4. Sectorización del Empleo").
#   3. La PET, la PEA, el empleo, el empleo adecuado y la PEI de cada mes
#      desde enero de 2025, en personas (hoja "1. Poblaciones").
#   4. El aporte de cada sector al crecimiento del empleo en diciembre de
#      cada año desde 2008 y en noviembre de 2026.
# Inputs:  data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx (tabulado)
# Outputs: data/intermediate/enemdu_tasas_mensuales.rds (base 1),
#   data/intermediate/enemdu_empleo_sector.rds (base 2),
#   data/intermediate/enemdu_poblaciones.rds (base 3),
#   data/intermediate/enemdu_aporte_anual.rds (base 4)
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readxl)
library(stringr)
library(tidyr)

input_path <- "data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx"

inicio_mensual <- ymd("2021-01-01")
inicio_serie <- ymd("2025-01-01")

meses_inec <- c(
  "ene", "feb", "mar", "abr", "may", "jun",
  "jul", "ago", "sep", "oct", "nov", "dic"
)

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# Hojas 1 y 2: una fila por periodo e indicador; la columna 4 es el total
# nacional. Las hojas no tienen nombres de columna, así que se leen por
# posición y se nombran al seleccionar.

tasas_raw <- suppressMessages(
  read_xlsx(
    input_path,
    sheet = "2. Tasas",
    range = cell_rows(c(3, NA)),
    col_names = FALSE,
    col_types = "text"
  )
) |>
  select(periodo = 2, indicador = 3, valor = 4)

poblaciones_raw <- suppressMessages(
  read_xlsx(
    input_path,
    sheet = "1. Poblaciones",
    range = cell_rows(c(3, NA)),
    col_names = FALSE,
    col_types = "text"
  )
) |>
  select(periodo = 2, indicador = 3, valor = 4)

# Hoja 4: la fila 2 trae los periodos y las filas 3 a 6 los cuatro sectores
# del bloque Nacional.

sector_raw <- suppressMessages(
  read_xlsx(
    input_path,
    sheet = "4. Sectorización del Empleo",
    range = cell_rows(2:6),
    col_names = FALSE,
    col_types = "text"
  )
)

# 2. Prepare data ----

# El INEC escribe los periodos como texto ("nov-26"); se llevan al primer
# día del mes. En la hoja de poblaciones se descartan las filas sin
# periodo.

tasas_raw <- tasas_raw |>
  mutate(
    fecha = make_date(
      2000L + as.integer(str_sub(periodo, 5, 6)),
      match(str_sub(periodo, 1, 3), meses_inec)
    )
  )

poblaciones_raw <- poblaciones_raw |>
  filter(str_detect(periodo, "^[a-z]{3}-[0-9]{2}$")) |>
  mutate(
    fecha = make_date(
      2000L + as.integer(str_sub(periodo, 5, 6)),
      match(str_sub(periodo, 1, 3), meses_inec)
    )
  )

# En la hoja 4, los años viejos vienen como fecha de Excel (por ejemplo,
# 42430) y los recientes como texto. Ambos se llevan al primer día del mes.

encabezados_sector <- tibble(
  col = names(sector_raw)[3:ncol(sector_raw)],
  periodo = unlist(sector_raw[1, 3:ncol(sector_raw)])
) |>
  mutate(
    serial = suppressWarnings(as.numeric(periodo)),
    fecha = case_when(
      !is.na(serial) ~ floor_date(
        as.Date(serial, origin = "1899-12-30"),
        "month"
      ),
      .default = make_date(
        2000L + suppressWarnings(as.integer(str_sub(periodo, 5, 6))),
        match(str_sub(periodo, 1, 3), meses_inec)
      )
    )
  ) |>
  select(col, fecha)

# Nombres cortos para los indicadores, las poblaciones y los sectores.

nombres_tasa <- tibble(
  indicador = c(
    "Desempleo (%)", "Empleo Adecuado/Pleno (%)", "Subempleo (%)",
    "Participación Global (%)"
  ),
  tasa = c(
    "Desempleo", "Empleo adecuado", "Subempleo", "Participación global"
  )
)

nombres_poblacion <- tibble(
  indicador = c(
    "Población en Edad de Trabajar (PET)",
    "Población Económicamente Activa", "Empleo", "Empleo Adecuado/Pleno",
    "Población Económicamente Inactiva"
  ),
  poblacion = c("PET", "PEA", "Empleo", "Empleo adecuado", "PEI")
)

nombres_sector <- tibble(
  sector_inec = c(
    "Sector Formal", "Sector Informal", "Empleo Doméstico",
    "No Clasificados por Sector"
  ),
  sector = c("Formal", "Informal", "Servicio doméstico", "No clasificado")
)

tasas_mensuales <- tasas_raw |>
  inner_join(nombres_tasa, by = join_by(indicador)) |>
  transmute(fecha, tasa, valor = as.numeric(valor)) |>
  filter(fecha >= inicio_mensual)

poblaciones_mensuales <- poblaciones_raw |>
  inner_join(nombres_poblacion, by = join_by(indicador)) |>
  transmute(fecha, poblacion, personas = as.numeric(valor)) |>
  filter(fecha >= inicio_serie)

empleo_total <- poblaciones_raw |>
  filter(indicador == "Empleo") |>
  transmute(fecha, empleo_total = as.numeric(valor))

# La hoja 4 da la participación de cada sector en el empleo; el empleo del
# sector es esa participación por el empleo total del mismo mes. Un guion
# en la hoja significa que ese periodo no tiene dato.

empleo_sector <- sector_raw |>
  slice(2:5) |>
  select(sector_inec = 2, 3:last_col()) |>
  pivot_longer(-sector_inec, names_to = "col", values_to = "participacion") |>
  left_join(encabezados_sector, by = join_by(col)) |>
  inner_join(empleo_total, by = join_by(fecha)) |>
  left_join(nombres_sector, by = join_by(sector_inec)) |>
  mutate(empleo = as.numeric(na_if(participacion, "-")) * empleo_total) |>
  select(fecha, sector, empleo, empleo_total)

# 3. Calculate estimates ----

# Cada mes se compara con el mismo mes del año anterior. El aporte es el
# cambio del sector en puntos del empleo total del año anterior, así que los
# cuatro aportes suman el crecimiento del empleo total.

empleo_anterior <- empleo_sector |>
  transmute(
    fecha = fecha + years(1),
    sector,
    empleo_anterior = empleo,
    total_anterior = empleo_total
  )

aporte_sector <- empleo_sector |>
  inner_join(empleo_anterior, by = join_by(fecha, sector)) |>
  mutate(
    cambio_empleo = empleo - empleo_anterior,
    aporte_pp = 100 * cambio_empleo / total_anterior,
    cambio_total = sum(cambio_empleo, na.rm = FALSE),
    crecimiento_pct = sum(aporte_pp, na.rm = FALSE),
    .by = fecha
  ) |>
  arrange(fecha, sector) |>
  select(
    fecha, sector, empleo_anterior, empleo, cambio_empleo, aporte_pp,
    cambio_total, crecimiento_pct
  )

empleo_sector <- aporte_sector |>
  filter(fecha >= inicio_serie)

# Para la serie larga se usa diciembre de cada año desde 2008, como en los
# boletines anuales, y noviembre de 2026, el último mes publicado.

aporte_anual <- aporte_sector |>
  filter(month(fecha) == 12 | fecha == max(fecha))

# 4. Write outputs ----

saveRDS(tasas_mensuales, "data/intermediate/enemdu_tasas_mensuales.rds")
saveRDS(empleo_sector, "data/intermediate/enemdu_empleo_sector.rds")
saveRDS(poblaciones_mensuales, "data/intermediate/enemdu_poblaciones.rds")
saveRDS(aporte_anual, "data/intermediate/enemdu_aporte_anual.rds")

message("Tasas, poblaciones y empleo por sector en data/intermediate/")
