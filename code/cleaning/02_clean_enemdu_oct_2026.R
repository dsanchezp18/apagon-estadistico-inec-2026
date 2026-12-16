# ============================================================
# Limpieza de la ENEMDU de junio a octubre de 2026 (tabulados del INEC)
# Author: Daniel Sanchez
# Purpose: Extraer del tabulado de mercado laboral los cuatro indicadores del
#   gráfico 6 (desempleo, subempleo, empleo adecuado e informalidad), a nivel
#   nacional, para el periodo base (mayo de 2026) y el periodo nuevo (octubre
#   de 2026). Las tres tasas salen de la hoja "2. Tasas". La informalidad es la
#   participación del sector informal en el empleo, de la hoja "4.
#   Sectorización del Empleo", igual que el 52,8 % del gráfico 1.
# Inputs:  data/raw/202610_Tabulados_Mercado_Laboral_EXCEL.xlsx
#   (el nombre exacto es el del archivo que publique el INEC)
# Outputs: data/intermediate/enemdu_oct_2026.rds
# ============================================================

# 0. Setup ----

library(dplyr)
library(lubridate)
library(readxl)
library(stringr)

input_path <- "data/raw/202610_Tabulados_Mercado_Laboral_EXCEL.xlsx"

periodo_base <- "may-26"
periodo_nuevo <- "oct-26"

meses_es <- c(
  "ene", "feb", "mar", "abr", "may", "jun",
  "jul", "ago", "sep", "oct", "nov", "dic"
)

dir.create("data/intermediate", recursive = TRUE, showWarnings = FALSE)

# 1. Read inputs ----

# Hoja 2: una fila por periodo e indicador. La columna 4 es el total nacional.

tasas_raw <- suppressMessages(read_xlsx(
  input_path,
  sheet = "2. Tasas",
  range = cell_rows(c(3, NA)),
  col_names = FALSE,
  col_types = "text"
)) |>
  select(periodo = 2, indicador = 3, valor = 4)

# Hoja 4: la fila 2 trae los periodos y las filas 3 a 6 los cuatro sectores
# del bloque Nacional.

sector_raw <- suppressMessages(read_xlsx(
  input_path,
  sheet = "4. Sectorización del Empleo",
  range = cell_rows(2:6),
  col_names = FALSE,
  col_types = "text"
))

# 2. Prepare data ----

nombres_tasa <- tibble(
  indicador = c("Desempleo (%)", "Subempleo (%)", "Empleo Adecuado/Pleno (%)"),
  indicador_grafico = c("Desempleo", "Subempleo", "Empleo adecuado")
)

tasas <- tasas_raw |>
  filter(periodo %in% c(periodo_base, periodo_nuevo)) |>
  inner_join(nombres_tasa, by = join_by(indicador)) |>
  transmute(indicador = indicador_grafico, periodo, valor = as.numeric(valor))

# Algunos encabezados de la hoja 4 son fechas de Excel (por ejemplo, 42430) y
# otros son texto ("oct-26"). Ambos se llevan al formato "oct-26". El valor es
# una participación entre 0 y 1; se multiplica por 100 para expresarlo en %.

informalidad <- tibble(
  periodo = unlist(sector_raw[1, 3:ncol(sector_raw)]),
  valor = unlist(sector_raw[3, 3:ncol(sector_raw)])
) |>
  mutate(
    fecha = as.Date(suppressWarnings(as.numeric(periodo)), origin = "1899-12-30"),
    periodo = if_else(
      is.na(fecha),
      periodo,
      paste0(meses_es[month(fecha)], "-", str_sub(year(fecha), 3, 4))
    )
  ) |>
  filter(periodo %in% c(periodo_base, periodo_nuevo)) |>
  transmute(
    indicador = "Ocupados en el sector informal",
    periodo,
    valor = 100 * as.numeric(valor)
  )

# 3. Calculate estimates ----

# El orden de los indicadores es el del gráfico 1, de arriba hacia abajo.

enemdu_oct <- bind_rows(tasas, informalidad) |>
  mutate(
    indicador = factor(
      indicador,
      levels = c(
        "Desempleo", "Subempleo", "Empleo adecuado",
        "Ocupados en el sector informal"
      )
    ),
    periodo = factor(periodo, levels = c(periodo_base, periodo_nuevo))
  ) |>
  arrange(indicador, periodo)

# 4. Write outputs ----

saveRDS(enemdu_oct, "data/intermediate/enemdu_oct_2026.rds")

message("ENEMDU de octubre de 2026 guardada en data/intermediate/")
