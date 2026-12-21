# ============================================================
# Reproducir el seguimiento "Navidad con datos"
# Author: Daniel Sanchez
# Purpose: Ejecutar en orden, desde la carpeta seguimiento-navidad, la
#   descarga de la ENEMDU, la limpieza, las estimaciones y los gráficos del
#   artículo de seguimiento al de "Apagón estadístico". Usa el tema de
#   gráficos del artículo original (../code/functions/tema.R).
# Inputs:  Sitio del INEC (tabulado de noviembre de 2026 y microdatos de
#   junio a noviembre de 2025 y de enero a noviembre de 2026)
# Outputs: outputs/graphs/grafico1 a grafico5 (.png y .svg),
#   outputs/tables/ (CSV de cifras y registro de la sesión)
# ============================================================

# 0. Setup ----

library(purrr)

dir.create("outputs/graphs", recursive = TRUE, showWarnings = FALSE)
dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

pipeline_scripts <- c(
  "code/cleaning/00_download_inec.R",
  "code/cleaning/01_clean_enemdu_tabulados.R",
  "code/cleaning/02_clean_enemdu_microdatos.R",
  "code/cleaning/03_clean_enemdu_pea.R",
  "code/analysis/00_estimate_intervalos_2026.R",
  "code/analysis/01_plot_grafico1_tasas.R",
  "code/analysis/02_plot_grafico2_empleo_sector.R",
  "code/analysis/03_estimate_ingresos.R",
  "code/analysis/04_plot_grafico3_ingresos.R",
  "code/analysis/05_estimate_salto_noviembre.R",
  "code/analysis/06_plot_grafico4_tramos.R",
  "code/analysis/07_plot_grafico5_adecuado_anual.R",
  "code/analysis/08_estimate_salto_detalle.R",
  "code/analysis/09_estimate_errores_inec.R",
  "code/analysis/10_estimate_salto_anios.R",
  "code/analysis/11_plot_graficos6_7_salto_anios.R",
  "code/analysis/12_plot_grafico8_aporte_anual.R",
  "code/analysis/13_estimate_pobreza_junio.R",
  "code/analysis/14_estimate_provincias.R"
)

# 1. Run the pipeline ----

# Cada script corre en su propio entorno para que los objetos no pasen de
# un paso a otro.

walk(
  pipeline_scripts,
  \(pipeline_script) {
    source(pipeline_script, local = new.env(), encoding = "UTF-8")
  }
)

# 2. Write run record ----

writeLines(
  capture.output(sessionInfo()),
  "outputs/tables/session_info.txt"
)

message("Seguimiento completo. Revisa outputs/.")
