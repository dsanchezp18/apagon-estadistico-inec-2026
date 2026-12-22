# ============================================================
# Descarga de la ENEMDU de 2021 a 2026
# Author: Daniel Sanchez
# Purpose: Bajar del sitio del INEC el tabulado de mercado laboral de
#   noviembre de 2026 (trae la serie mensual completa), los tabulados de
#   pobreza de diciembre de 2025 y de junio de 2026 (el de junio trae la
#   serie semestral hasta junio de 2026) y los microdatos
#   de personas, en su versión de datos abiertos, de estos meses: junio a
#   noviembre de 2025, enero a noviembre de 2026, octubre y noviembre de
#   2021 a 2024, y junio a septiembre de 2023. De cada zip de microdatos se
#   guarda solo el archivo de personas. El INEC no tiene API; las URL son
#   las de cada página mensual de Ecuador en Cifras, revisadas el 20 y 21
#   de diciembre de 2026.
# Inputs:  Sitio del INEC (ecuadorencifras.gob.ec)
# Outputs: data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx (empleo),
#   data/raw/202512_Tabulados_Pobreza_EXCEL.xlsx (pobreza a diciembre de 2025),
#   data/raw/202606_Tabulados_Pobreza_EXCEL.xlsx (pobreza a junio de 2026),
#   data/raw/enemdu_persona_AAAA_MM.csv (29 archivos)
# ============================================================

# 0. Setup ----

library(dplyr)
library(purrr)
library(stringr)

options(timeout = 600)

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

url_base <- "https://www.ecuadorencifras.gob.ec/documentos/web-inec/EMPLEO"

meses_carpeta <- c(
  "01" = "Enero", "02" = "Febrero", "03" = "Marzo", "04" = "Abril",
  "05" = "Mayo", "06" = "Junio", "07" = "Julio", "08" = "Agosto",
  "09" = "Septiembre", "10" = "Octubre", "11" = "Noviembre"
)

# 1. Download tabulados ----

download.file(
  str_c(
    url_base,
    "/2026/Noviembre_2026/202611_Tabulados_Mercado_Laboral_EXCEL.XLSX"
  ),
  "data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx",
  mode = "wb"
)

# El tabulado de pobreza viene en un zip junto con su versión en CSV; solo
# se guarda el Excel.

download.file(
  str_c(
    "https://www.ecuadorencifras.gob.ec/documentos/web-inec/POBREZA/2025/",
    "Diciembre/tabulados_pobreza_diciembre_2025.zip"
  ),
  "data/raw/tabulados_pobreza_2025_12.zip",
  mode = "wb"
)

unzip(
  "data/raw/tabulados_pobreza_2025_12.zip",
  files = "202512_Tabulados_Pobreza_EXCEL.XLSX",
  exdir = "data/raw"
)

file.rename(
  "data/raw/202512_Tabulados_Pobreza_EXCEL.XLSX",
  "data/raw/202512_Tabulados_Pobreza_EXCEL.xlsx"
)

file.remove("data/raw/tabulados_pobreza_2025_12.zip")

# El tabulado de pobreza de junio de 2026 salió en la página "Pobreza -
# junio 2026" la noche del 20 al 21 de diciembre de 2026, sin anuncio. Su
# zip trae el Excel con nombre en minúsculas.

download.file(
  str_c(
    "https://www.ecuadorencifras.gob.ec/documentos/web-inec/POBREZA/2026/",
    "Junio/tabulados_pobreza_jun_2026.zip"
  ),
  "data/raw/tabulados_pobreza_2026_06.zip",
  mode = "wb"
)

unzip(
  "data/raw/tabulados_pobreza_2026_06.zip",
  files = "202606_Tabulados_Pobreza_EXCEL.xlsx",
  exdir = "data/raw"
)

file.remove("data/raw/tabulados_pobreza_2026_06.zip")

# 2. Download microdatos ----

# Una fila por mes a bajar. De 2025 solo se bajan junio a noviembre. Los
# zips de junio a noviembre de 2026 terminan en "_CSV_FINAL" y los demás en
# "_CSV". Las carpetas de 2021 y 2022 no siguen un solo patrón, así que las
# de octubre y noviembre de 2021 a 2024 van escritas a mano. Junio a
# septiembre de 2023 son los primeros meses de los alcaldes elegidos ese
# año.

microdatos <- expand.grid(
  anio = c("2025", "2026"),
  mes = names(meses_carpeta),
  stringsAsFactors = FALSE
) |>
  filter(anio == "2026" | mes >= "06") |>
  mutate(carpeta = str_c(meses_carpeta[mes], "_", anio)) |>
  bind_rows(
    tibble(
      anio = rep(c("2021", "2022", "2023", "2024"), each = 2),
      mes = rep(c("10", "11"), times = 4),
      carpeta = c(
        "Octubre-2021", "Noviembre-2021", "Octubre-2022", "Noviembre_2022",
        "Octubre_2023", "Noviembre_2023", "Octubre_2024", "Noviembre_2024"
      )
    ),
    tibble(
      anio = "2023",
      mes = c("06", "07", "08", "09"),
      carpeta = str_c(meses_carpeta[mes], "_2023")
    )
  ) |>
  mutate(
    sufijo = if_else(anio == "2026" & mes >= "06", "_CSV_FINAL", "_CSV"),
    url = str_c(
      url_base, "/", anio, "/", carpeta,
      "/2_BDD_DATOS_ABIERTOS_ENEMDU_", anio, "_", mes, sufijo, ".zip"
    ),
    archivo_zip = str_c("data/raw/enemdu_", anio, "_", mes, ".zip"),
    archivo_csv = str_c("enemdu_persona_", anio, "_", mes, ".csv")
  )

# Cada zip trae personas, hogares y consumidor; solo se extrae personas.
# Algunos zips (julio de 2025) guardan los archivos dentro de una carpeta,
# así que el archivo de personas se busca por nombre y se extrae sin la
# carpeta. El zip se borra después de extraerlo.

microdatos |>
  select(url, archivo_zip, archivo_csv) |>
  pwalk(\(url, archivo_zip, archivo_csv) {
    download.file(url, archivo_zip, mode = "wb")
    contenido <- unzip(archivo_zip, list = TRUE)$Name
    unzip(
      archivo_zip,
      files = contenido[str_ends(contenido, archivo_csv)],
      exdir = "data/raw",
      junkpaths = TRUE
    )
    file.remove(archivo_zip)
  })

message("Tabulados y microdatos guardados en data/raw/")
