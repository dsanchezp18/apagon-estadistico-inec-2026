# ============================================================
# Reproducir los gráficos del artículo Apagón estadístico
# Author: Daniel Sanchez
# Purpose: Ejecutar en orden los scripts de los gráficos desde la raíz del
#   repositorio. Los datos de cada gráfico se compilaron a mano a partir de
#   documentos del INEC y no se descargan; el gráfico 5 se calcula desde el
#   tabulado del INEC guardado en data/raw. Renderizar el HTML archivado es
#   un paso aparte (code/setup/render_articulo_html.R).
# Inputs:  Los scripts de code/cleaning y code/analysis, y los archivos de
#   data/raw
# Outputs: outputs/graphs/grafico1 a grafico5 (.png y .svg)
# ============================================================

# 0. Setup ----

library(purrr)

dir.create("outputs/graphs", recursive = TRUE, showWarnings = FALSE)

pipeline_scripts <- c(
  "code/cleaning/01_clean_enemdu_empleo_sector.R",
  "code/analysis/01_plot_grafico1_enemdu.R",
  "code/analysis/02_plot_grafico2_convocatorias.R",
  "code/analysis/03_plot_grafico3_censos.R",
  "code/analysis/04_plot_grafico4_cronologia.R",
  "code/analysis/05_export_observable_json.R",
  "code/analysis/06_plot_grafico5_empleo_creado.R"
)

# 1. Run the pipeline ----

# Cada script corre en su propio entorno para que los objetos no pasen de
# un paso a otro; un stop() en cualquier script detiene la corrida.

walk(
  pipeline_scripts,
  \(pipeline_script) {
    source(pipeline_script, local = new.env(), encoding = "UTF-8")
  }
)

# 2. Write run record ----

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

writeLines(
  capture.output(sessionInfo()),
  "outputs/tables/session_info.txt"
)

message("Pipeline completo. Revisa outputs/.")
