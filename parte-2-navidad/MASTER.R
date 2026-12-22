# ============================================================
# Reproducir la parte 2: "Navidad con datos"
# Author: Daniel Sanchez
# Purpose: Ejecutar en orden, desde la carpeta parte-2-navidad, la
#   descarga de la ENEMDU, la limpieza, las estimaciones y los gráficos del
#   seguimiento al artículo "Apagón estadístico" (parte 1). Los gráficos
#   del artículo son grafico1 a grafico6; los que se quitaron del texto se
#   guardan como recorte_*. Usa el tema común de ../code/functions/tema.R.
# Inputs:  Sitio del INEC (tabulados de mercado laboral y de pobreza, y
#   microdatos de personas de 2021 a 2026)
# Outputs: outputs/graphs/ (.png y .svg), outputs/tables/ (CSV de cifras y
#   registro de la sesión), data/intermediate/ y data/final/ (.rds)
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
  "code/analysis/01_estimate_intervalos_2026.R",
  "code/analysis/02_estimate_ingresos.R",
  "code/analysis/03_estimate_salto_noviembre.R",
  "code/analysis/04_estimate_salto_detalle.R",
  "code/analysis/05_estimate_errores_inec.R",
  "code/analysis/06_estimate_salto_anios.R",
  "code/analysis/07_estimate_pobreza_junio.R",
  "code/analysis/08_estimate_pobreza_semestral.R",
  "code/analysis/09_estimate_provincias.R",
  "code/analysis/10_estimate_ciudades.R",
  "code/analysis/11_plot_grafico1_adecuado_anual.R",
  "code/analysis/12_plot_grafico2_tramos.R",
  "code/analysis/13_plot_grafico3_categoria.R",
  "code/analysis/14_plot_grafico4_pruebas.R",
  "code/analysis/15_plot_grafico5_pobreza.R",
  "code/analysis/16_plot_grafico6_ciudades.R",
  "code/analysis/17_plot_recorte_desempleo.R",
  "code/analysis/18_plot_recorte_empleo_sector.R",
  "code/analysis/19_plot_recorte_ingresos.R",
  "code/analysis/20_plot_recorte_rama.R",
  "code/analysis/21_plot_recorte_aporte_anual.R",
  "code/analysis/22_plot_recorte_provincias.R",
  "code/analysis/23_export_observable_json.R",
  "code/analysis/24_estimate_brecha_pesos.R",
  "code/analysis/25_estimate_robustez_pesos.R"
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

message("Parte 2 completa. Revisa outputs/.")
