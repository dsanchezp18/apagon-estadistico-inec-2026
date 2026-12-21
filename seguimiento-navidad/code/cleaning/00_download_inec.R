# ============================================================
# Descarga de la ENEMDU de 2025 y 2026
# Author: Daniel Sanchez
# Purpose: Bajar del sitio del INEC el tabulado de mercado laboral de
#   noviembre de 2026 (trae la serie mensual completa) y los microdatos de
#   personas de junio a noviembre de 2025 y de enero a noviembre de 2026, en
#   su versión de datos abiertos. De cada zip de microdatos se guarda solo
#   el archivo de personas. El INEC no tiene API; las URL son las de cada
#   página mensual de Ecuador en Cifras, revisadas el 20 y 21 de diciembre
#   de 2026.
# Inputs:  Sitio del INEC (ecuadorencifras.gob.ec)
# Outputs: data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx,
#   data/raw/enemdu_persona_AAAA_MM.csv (17 archivos)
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

# 1. Download tabulado ----

download.file(
  str_c(
    url_base,
    "/2026/Noviembre_2026/202611_Tabulados_Mercado_Laboral_EXCEL.XLSX"
  ),
  "data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx",
  mode = "wb"
)

# 2. Download microdatos ----

# Los zips de junio a noviembre de 2026 terminan en "_CSV_FINAL" y los demás
# en "_CSV". De 2025 solo se bajan junio a noviembre. Cada
# zip trae personas, hogares y consumidor; solo se extrae personas. Algunos
# zips (julio de 2025) guardan los archivos dentro de una carpeta, así que
# el archivo de personas se busca por nombre y se extrae sin la carpeta.

microdatos <- expand.grid(
  anio = c("2025", "2026"),
  mes = names(meses_carpeta),
  stringsAsFactors = FALSE
) |>
  filter(anio == "2026" | mes >= "06") |>
  mutate(
    sufijo = if_else(anio == "2026" & mes >= "06", "_CSV_FINAL", "_CSV"),
    url = str_c(
      url_base, "/", anio, "/", meses_carpeta[mes], "_", anio,
      "/2_BDD_DATOS_ABIERTOS_ENEMDU_", anio, "_", mes, sufijo, ".zip"
    ),
    archivo_zip = str_c("data/raw/enemdu_", anio, "_", mes, ".zip"),
    archivo_csv = str_c("enemdu_persona_", anio, "_", mes, ".csv")
  )

walk(
  seq_len(nrow(microdatos)),
  \(fila) {
    descarga <- microdatos[fila, ]
    download.file(descarga$url, descarga$archivo_zip, mode = "wb")
    contenido <- unzip(descarga$archivo_zip, list = TRUE)$Name
    unzip(
      descarga$archivo_zip,
      files = contenido[str_ends(contenido, descarga$archivo_csv)],
      exdir = "data/raw",
      junkpaths = TRUE
    )
    file.remove(descarga$archivo_zip)
  }
)

message("Tabulado y microdatos guardados en data/raw/")
