# Repositorio de replicación de El Quantificador

Este repositorio reúne los datos, el código y los artículos de la serie sobre
el apagón estadístico del INEC en 2026, publicada en
[El Quantificador](https://elquantificador.org/), el blog de análisis
cuantitativo del Laboratorio de Investigación para el Desarrollo del Ecuador
(LIDE).

El repositorio tiene dos partes, cada una con su artículo, su código, sus
datos y su `MASTER.R`:

| Parte | Artículo | Estado |
|---|---|---|
| [`parte-1-apagon/`](parte-1-apagon/) | [Apagón estadístico: ¿qué está pasando en el INEC en 2026?](https://elquantificador.org/post/economia/2026-10-09-apagon-estadistico-inec/) | Publicado el 9 de octubre de 2026 |
| [`parte-2-navidad/`](parte-2-navidad/) | [El INEC nos dejó en visto seis meses y volvió para Navidad: ¿regalo o carbón?](https://elquantificador.org/post/economia/2026-12-21-inec-regalo-o-carbon/) | Publicado el 21 de diciembre de 2026 |

Los datos propios de cada artículo (título, autoría, fuentes, estado y
salidas) están en el `documentation/ficha.md` de cada parte.

## Cómo replicar

1. Clona el repositorio y abre el archivo `.Rproj` de la raíz con RStudio, o
   abre una terminal en la raíz del repositorio.
2. Instala los paquetes de R que figuran en la ficha de cada parte.
3. Entra a la carpeta de la parte y corre su `MASTER.R`:

   ```text
   cd parte-2-navidad
   Rscript MASTER.R
   ```

Cada `MASTER.R` corre desde su propia carpeta. La parte 1 rehace sus
gráficos a partir de cifras compiladas a mano. La parte 2 descarga del INEC
los tabulados y los microdatos de la ENEMDU (unos 130 MB que no se
versionan), los limpia, calcula los resultados y escribe tablas y figuras en
`outputs/`.

Los gráficos de las dos partes usan el mismo tema, `code/functions/tema.R`,
en la raíz.

## Requisitos

- R y los paquetes listados en la ficha de cada parte.
- Los scripts no instalan paquetes. Si falta alguno, R se detiene en
  `library()` y te dice cuál es.
- Para revisar el estilo del código: `lintr` (con el `.lintr` de la raíz) y
  `styler`.

## Estructura

```text
code/functions/        Tema de gráficos común a las dos partes
code/pdf/              Generador del PDF de cada artículo, fuera del pipeline
parte-1-apagon/        Artículo de octubre de 2026 (publicado)
parte-2-navidad/       Seguimiento de diciembre de 2026
```

Dentro de cada parte:

```text
MASTER.R               Punto de entrada: ejecuta el pipeline en orden
article/               Texto del artículo e imágenes
code/cleaning/         Descarga y limpieza de cada fuente
code/analysis/         Cálculos, tablas y figuras
data/raw/              Descargas originales, sin modificar
data/intermediate/     Bases limpias por fuente (no se versionan)
data/final/            Bases listas para el análisis (no se versionan)
documentation/         Ficha del artículo, fuentes y notas
outputs/graphs/        Figuras generadas por el código
outputs/tables/        Tablas generadas por el código
outputs/pdf/           PDF del artículo publicado (se versiona)
```

## Datos

Las fuentes de cada artículo están en su ficha, con su enlace oficial. Los
datos que no se pueden volver a descargar se versionan en `data/raw/`; los
microdatos de la ENEMDU no, porque el script de descarga los vuelve a bajar.
Los datos de terceros conservan los términos de su fuente (ver
`DATA-NOTICE.md`).

## PDF del artículo

`code/pdf/build_pdf.py` arma el PDF de una parte con el diseño de la revista
de El Quantificador, a partir de su `article/index.md`, y lo escribe en su
`outputs/pdf/`. Desde la raíz:

```text
python code/pdf/build_pdf.py parte-2-navidad --knit --site ../quantificador
python code/pdf/check_pdf.py parte-2-navidad/outputs/pdf/<fecha>-<slug>.pdf
```

`--knit` renderiza `article/index.Rmd` a `article/index.md` antes de
convertir. Un PDF que no pasa `check_pdf.py` no se publica. Los requisitos
(Typst, Pandoc y Python) y el front matter que necesita el artículo están en
[`code/pdf/README.md`](code/pdf/README.md). En el sitio, el `pdf_repo` de
cada artículo en `revista/editions.yaml` debe apuntar a la carpeta de su
parte.

## Licencias y cómo citar

- **Código:** [MIT](LICENSE).
- **Texto, figuras y tablas:** [CC BY-NC 4.0](LICENSE-content).
- **Estilo de citas `parte-1-apagon/article/citation-es.csl`:** CC BY-SA 3.0; sus créditos
  y licencia están en el archivo.
- **Datos de terceros:** conservan los términos de su fuente
  ([aviso](DATA-NOTICE.md)).
- **Nombre y logotipos:** todos los derechos reservados.

Las cifras y resultados pueden citarse libremente. Menciona a los autores y a
El Quantificador (LIDE) y enlaza la publicación original. Los usos comerciales
de gráficos, tablas o texto requieren autorización previa:
elquantificador@laboratoriolide.org. Ver también `CITATION.cff` y
`CONTRIBUTING.md`.
