# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** Apagón estadístico: ¿qué está pasando en el INEC en 2026?
- **Autoría:** Daniel Sánchez Pazmiño
- **Fecha de publicación:** 2026-10-09
- **Artículo publicado:** <https://elquantificador.org/post/economia/2026-10-09-apagon-estadistico-inec/>
- **Categoría:** Economía y Política
- **Edición:** Julio-Diciembre 2026

## Estado

Publicado. `article/index.md` guarda el texto tal como salió en el sitio y
`pdf/articulos/2026-10-09-apagon.pdf` es su PDF. El gráfico 2 (convocatorias
del INEC) se retiró del artículo el 24 de noviembre de 2026; su script y sus
salidas se conservan solo como archivo histórico.

## Pregunta y alcance

Al publicarse el artículo, Ecuador no tenía cifras oficiales nuevas de empleo
desde junio de 2026. El artículo revisa los documentos del INEC y del Banco
Mundial sobre el cambio de marco muestral que se probó, la decisión de retomar
el diseño de 2010 y el atraso cuya causa aún no establecen las fuentes. No hay
estimación estadística: los gráficos presentan cifras publicadas y una
cronología, compiladas a mano.

## Requisitos

- R 4.5 o posterior (corrida verificada con R 4.5.2; ver
  `outputs/tables/session_info.txt`).
- Paquetes de R: dplyr, forcats, ggplot2, lubridate, purrr, ragg, readr,
  readxl, scales, stringr, svglite, tidyr.
- Para volver a generar el HTML archivado del artículo:
  [Quarto](https://quarto.org/) y `Rscript code/setup/render_articulo_html.R`.
- No hay descargas automáticas. Los datos se compilaron a mano (ver abajo).

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| ENEMDU, mercado laboral (mayo de 2026) y pobreza por ingresos (diciembre de 2025) | INEC | 2025-2026 | Manual: cifras compiladas en `data/raw/grafico1_enemdu.csv` | `code/analysis/01_plot_grafico1_enemdu.R` |
| Convocatorias de *Trabaja con nosotros* (gráfico retirado) | INEC | 2026 | Manual: copia de la página y recuentos en `data/raw/` | `code/analysis/02_plot_grafico2_convocatorias.R` |
| Censo de Población y Vivienda 2010 y 2022 | INEC | 2010 y 2022 | Manual: cifras compiladas en `data/raw/grafico3_censos.csv` | `code/analysis/03_plot_grafico3_censos.R` |
| Contratos, actas, términos de referencia y ayudas memoria de la transición ENEMDU-ENCIET | INEC y Banco Mundial | 2024-2026 | Manual: fechas compiladas en `data/raw/grafico4_cronologia.csv` | `code/analysis/04_plot_grafico4_cronologia.R` |
| Tabulados del mercado laboral, hojas «1. Poblaciones» y «4. Sectorización del Empleo» (gráfico 5, aún no publicado) | INEC | 2007-2026 | Archivo del INEC de noviembre de 2026, descargado el 2026-12-20 de <https://www.ecuadorencifras.gob.ec/documentos/web-inec/EMPLEO/2026/Noviembre_2026/202611_Tabulados_Mercado_Laboral_EXCEL.XLSX> y guardado en `data/raw/202611_Tabulados_Mercado_Laboral_EXCEL.xlsx` | `code/cleaning/01_clean_enemdu_empleo_sector.R` y `code/analysis/06_plot_grafico5_empleo_creado.R` |
| Calendario de operaciones 2026 y boletín del REESS de mayo de 2026 | INEC | 2026 | Copias guardadas el 2026-10-07 | No las lee el código |

`data/raw/` se versiona porque no hay forma de volver a descargar estos datos:
los CSV se compilaron a mano a partir de documentos y las copias guardan
versiones de páginas y archivos que pueden cambiar o desaparecer.
`grafico2_enemdu_desglose.csv` y `convocatorias_inec.csv` documentan el
gráfico 2 retirado y el código no los lee. Las referencias completas, con la
numeración del artículo, están en la sección del README anterior.

## Cómo replicar

`Rscript MASTER.R` corre el script de limpieza de `code/cleaning/` y los scripts
de `code/analysis/`, cada uno en su propio entorno, y escribe
`outputs/graphs/grafico1` a `grafico5` en PNG
(8 × 6,4 pulgadas, 300 dpi) y SVG, más `outputs/tables/session_info.txt`. El
tema, la paleta y el formato de números es-EC están en `code/functions/tema.R`.

La corrida del 2026-11-29 reprodujo byte a byte `grafico1.png` y
`grafico3.png` de `article/images/`. `grafico4` salió con diferencias de
subpíxel en el ancho del texto (mismas etiquetas, fechas y posiciones); se
conservó la versión publicada en `outputs/graphs/`.

## Salidas

- `outputs/graphs/grafico1.png` y `.svg`: indicadores de mercado laboral y
  pobreza, nacional.
- `outputs/graphs/grafico2.png` y `.svg`: convocatorias del INEC (retirado).
- `outputs/graphs/grafico3.png` y `.svg`: indicadores de población, hogares y
  vivienda, censos de 2010 y 2022.
- `outputs/graphs/grafico4.png` y `.svg`: línea de tiempo de la transición de
  la ENEMDU a la ENCIET.
- `outputs/graphs/grafico5.png` y `.svg`: aporte de cada tipo de empleo al
  crecimiento del empleo total entre un mes y el mismo mes del año siguiente,
  en puntos porcentuales, con el cambio en miles de personas en la etiqueta:
  ganancias en azul y pérdidas en rojo. Los aportes suman el crecimiento
  total. Con el tabulado de noviembre de 2026, el gráfico compara noviembre de
  2025 con noviembre de 2026. Para otro periodo, copia el tabulado nuevo del
  INEC a `data/raw/`, cambia `input_path` en el script de limpieza y
  `mes_grafico` en el del gráfico, y revisa los límites del eje. Las cifras de
  mayo de 2025 y mayo de 2026 son las mismas en los tabulados de mayo y de
  noviembre de 2026. No está en el artículo publicado.
- `outputs/tables/session_info.txt`: registro de la corrida.
- `article/images/grafico1.png`, `grafico3.png` y `grafico4.png`: copias de
  las figuras publicadas (el pipeline no las copia).

## Material archivado

- `documentation/archive/articulo/`: texto del artículo en Markdown, su HTML
  renderizado y la hoja de estilo, tal como estaban en el repositorio.

## Licencia

Como el resto de El Quantificador, el código se publica bajo licencia MIT
(`LICENSE`) y el texto, las figuras y las tablas bajo CC BY-NC 4.0
(`LICENSE-content`). Hasta noviembre de 2026 el texto y las figuras se
publicaban bajo CC BY 4.0; las copias obtenidas antes de ese cambio conservan
esa licencia.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información. Las rutas
`R/`, `figuras/`, `data/*.csv` y `articulo/` corresponden ahora a
`code/analysis/` (y `code/functions/tema.R`), `outputs/graphs/`, `data/raw/` y
`documentation/archive/articulo/`.

### Apagón estadístico: ¿qué está pasando en el INEC en 2026?

Repositorio público del artículo de [El Quantificador](https://github.com/elquantificador) "Apagón estadístico: ¿qué está pasando en el INEC en 2026?", de Daniel Sánchez Pazmiño (octubre de 2026).

Al publicarse el artículo, Ecuador no tenía cifras oficiales nuevas de empleo desde junio de 2026. El artículo revisa los documentos del INEC y del Banco Mundial sobre el cambio de marco que se probó, la decisión de retomar el diseño de 2010 y el atraso cuya causa aún no establecen las fuentes. Aquí se pueden reproducir los gráficos publicados.

[Artículo actualizado](https://elquantificador.org/post/economia/2026-10-09-apagon-estadistico-inec/) · [PDF de El Quantificador](https://elquantificador.org/revista/articulos/2026-10-09-apagon.pdf)

#### Estructura

```text
articulo/apagon-estadistico.md   texto completo del artículo
articulo/apagon-estadistico.html  el artículo renderizado, con las figuras
data/                            un CSV por gráfico
data/raw/                        copias de fuentes que pueden cambiar o desaparecer
R/                               un script por gráfico y un script que corre todo
figuras/                         salidas en PNG (300 dpi) y SVG
```

#### Cómo reproducir los gráficos

1. Clona el repositorio y abre una terminal en la raíz.
2. Instala R (4.5 o posterior) y los paquetes `dplyr`, `forcats`, `ggplot2`, `lubridate`, `ragg`, `readr`, `scales`, `stringr`, `svglite` y `tidyr`.
3. Corre:

```bash
Rscript R/00_run_all.R
```

Cada script (`R/01_grafico1.R` a `R/04_grafico4.R`) también corre por separado desde la raíz. Todos leen el CSV de `data/`, grafican con ggplot2 y guardan en `figuras/`. El tema, la paleta, el logo y el formato de números es-EC (coma decimal) están en `R/tema.R`, que sigue el estilo de las figuras públicas de [enighur-quantificador](https://github.com/elquantificador/enighur-quantificador): `theme_classic` de 12 pt, lienzo de 8 x 6,4 pulgadas a 300 dpi y sin título ni pie dentro de la imagen (van en el texto del artículo).

Para volver a generar el HTML del artículo con las figuras (necesita [Quarto](https://quarto.org/) instalado):

```bash
Rscript R/05_render_html.R
```

#### Gráficos y datos

| Gráfico | Datos | Salidas |
|---|---|---|
| 1. Indicadores de mercado laboral y pobreza, nacional, mayo de 2026 y diciembre de 2025 (%) | `data/grafico1_enemdu.csv` | `figuras/grafico1.png`, `.svg` |
| 2. Convocatorias del INEC (gráfico retirado el 24 de noviembre de 2026; solo archivo histórico) | `data/grafico2_convocatorias.csv`, `data/grafico2_enemdu_desglose.csv` | `figuras/grafico2.png`, `.svg` |
| 3. Indicadores de población, hogares y vivienda, nacional, censos de 2010 y 2022 | `data/grafico3_censos.csv` | `figuras/grafico3.png`, `.svg` |
| 4. Línea de tiempo de la transición de la ENEMDU a la ENCIET, noviembre de 2024 a diciembre de 2026 | `data/grafico4_cronologia.csv` | `figuras/grafico4.png`, `.svg` |

Notas sobre los datos:

- Gráfico 1: el mercado laboral es de mayo de 2026 y la pobreza por ingresos, de diciembre de 2025. Fuente: INEC, ENEMDU.
- Gráfico 2 (retirado): no se recuperó la captura original del 6 de octubre de 2026 y la copia del 7 de octubre no reproduce el recuento publicado por operación. Los CSV agregados y las salidas se conservan solo como archivo histórico, no como evidencia vigente. Las filas del archivo corresponden a cargos por lugar de trabajo, no a vacantes individuales ni a personas contratadas. Las convocatorias no prueban que se haya hecho el operativo de campo ni que existan datos de junio a octubre.
- Gráfico 3: los porcentajes son sobre el total de hogares o de viviendas. Fuente: INEC, Censo de Población y Vivienda 2010 y 2022.
- Gráfico 4: el segundo contrato se marca el 20 de abril de 2026, fecha de su terminación por mutuo acuerdo. Según el [acta del INEC](https://www.ecuadorencifras.gob.ec/documentos/web-inec/Adquisiciones/Procesos_adquisiciones_Banco_Mundial/2026/enemdu-enciet-533831/2.1_acta_de_terminacion_de_contrato.pdf), no hubo actividades contractuales, entregables ni pagos. El primer contrato de empalme va del 19 de julio al 30 de noviembre de 2025, que son los 135 días de plazo de ejecución de sus términos de referencia (fechados el 16 de junio de 2025).

#### Fuentes guardadas en `data/raw/`

Copias de documentos que pueden cambiar o desaparecer, con la fecha de descarga (7 de octubre de 2026) en el nombre:

- `calendario_operaciones_2026_descargado_2026-10-07.xlsx`: calendario de operaciones estadísticas 2026 del INEC. Origen: <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Calendario_Estadistico/Calendario_estadistico_2026/files/operaciones.xlsx>
- `boletin_reess_2026-05_descargado_2026-10-07.pdf`: boletín del Registro Estadístico de Empleo en la Seguridad Social (REESS) de mayo de 2026. Origen: <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Estadistica_empleo_seguridad_social/2026/mayo/05_2026_Boletin_REESS.pdf>
- `trabaja_con_nosotros_descargado_2026-10-07.html`: copia de la página *Trabaja con nosotros* del INEC, <https://www.ecuadorencifras.gob.ec/institucional/trabaja-con-nosotros/>.
- `convocatorias_inec.csv`: archivo del 7 de octubre con 83 filas y plazos entre el 13 de septiembre y el 9 de octubre de 2026. Cada fila recoge un cargo por lugar de trabajo; la columna `cuenta_como_puesto` excluye tres servicios de transporte. Las 80 filas restantes incluyen al menos un cargo con plazo del 9 de octubre, fuera de la ventana del Gráfico 2 retirado, y no reproducen su desglose por operación.

#### Fuentes

La numeración es la del artículo.

##### Fuentes primarias (INEC y Banco Mundial)

[1] Instituto Nacional de Estadística y Censos. (s.f.). *ENEMDU-2026*. Recuperado el 6 de octubre de 2026, de <https://www.ecuadorencifras.gob.ec/enemdu-2026/>

[3] Instituto Nacional de Estadística y Censos. (s.f.). *Calendario de Operaciones Estadísticas 2026*. Recuperado el 6 de octubre de 2026, de <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Calendario_Estadistico/Calendario_estadistico_2026/>

[11] Instituto Nacional de Estadística y Censos. (2021). *Recálculo de las estadísticas de empleo y pobreza: septiembre 2020 - mayo 2021* \[Nota técnica\]. <https://www.ecuadorencifras.gob.ec/documentos/web-inec/EMPLEO/2021/Nota_tecnica/202106_Nota_tecnica_ENEMDU.pdf>

[12] Instituto Nacional de Estadística y Censos. (2023, 21 de septiembre). *Ecuador creció en 2.5 millones de personas entre 2010 y 2022*. <https://www.ecuadorencifras.gob.ec/ecuador-crecio-en-2-5-millones-de-personas-entre-2010-y-2022/>

[18] Banco Mundial. (2022, 1 de julio). *El Banco Mundial aprueba un crédito por US$80 millones para fortalecer el Sistema Nacional de Estadísticas en Ecuador* \[Comunicado de prensa\]. <https://www.bancomundial.org/es/news/press-release/2022/07/01/banco-mundial-aprueba-credito-fortalecer-sistema-nacional-estadisticas-ecuador>

[23] Instituto Nacional de Estadística y Censos. (2024, 20 de marzo). *El INEC ratificó la validez, veracidad y confiabilidad del Censo Ecuador 2022*. <https://www.ecuadorencifras.gob.ec/el-inec-ratifico-la-validez-veracidad-y-confiabilidad-del-censo-ecuador-2022/>

[24] Banco Mundial. (2026). *Proyecto de Fortalecimiento del Sistema Estadístico Nacional – P178564: Misión de supervisión del proyecto, 23 de febrero al 5 de marzo de 2026. Ayuda memoria*. <https://documents.worldbank.org/curated/en/099033026133017132/pdf/P178564-f13ead93-dbc7-4aff-92e8-623602605618.pdf>

[26] Banco Mundial. (2025). *Proyecto de Fortalecimiento del Sistema Estadístico Nacional – P178564: Misión de supervisión del proyecto, 12-22 de agosto, 2025. Ayuda memoria*. <https://documents.worldbank.org/curated/en/099091625153551890/pdf/P178564-24a02511-f1bc-482d-b7f1-fe5cf5c13a23.pdf>

[27] Instituto Nacional de Estadística y Censos. (2025, 16 de junio). *Términos de referencia: Servicios de consultoría para empalme de series con ENEMDU – C2 – ENCIET* (EC-INEC-489713-CS-INDV). <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Adquisiciones/Procesos_adquisiciones_Banco_Mundial/2025/empalme/2.TERMINOS_DE_REFERENCIA.pdf>

[28] Instituto Nacional de Estadística y Censos. (2026, 3 de marzo). *Informe de necesidad: Servicios de consultoría para reconstrucción de series de mercado laboral, pobreza y desigualdad por cambio de marco muestral ENEMDU – C2 – ENCIET* (EC-INEC-533831-CS-INDV). <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Adquisiciones/Procesos_adquisiciones_Banco_Mundial/2026/enemdu-enciet-533831/14-INFORME_DE_NECESIDAD.pdf>

[29] Instituto Nacional de Estadística y Censos. (2026). *Contratación de servicios de consultoría para reconstrucción de series de mercado laboral, pobreza y desigualdad por cambio de marco muestral ENEMDU – C2 – ENCIET* \[Contrato\] (EC-INEC-533831-CS-INDV). <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Adquisiciones/Procesos_adquisiciones_Banco_Mundial/2026/enemdu-enciet-533831/59_CONTRATO.pdf>

[30] Instituto Nacional de Estadística y Censos. (2026, 3 de marzo). *Términos de referencia: Servicios de consultoría para reconstrucción de series de mercado laboral, pobreza y desigualdad por cambio de marco muestral ENEMDU – C2 – ENCIET* (EC-INEC-533831-CS-INDV). <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Adquisiciones/Procesos_adquisiciones_Banco_Mundial/2026/enemdu-enciet-533831/17-TERMINOS_DE_REFERENCIA.pdf>

[31] Instituto Nacional de Estadística y Censos. (2026, julio). *Boletín técnico: Registro Estadístico de Empleo en la Seguridad Social (REESS), mayo 2026* (Boletín técnico N.° 7-2026-REESS). <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Estadisticas_Economicas/Estadistica_empleo_seguridad_social/2026/mayo/05_2026_Boletin_REESS.pdf>

[32] Instituto Nacional de Estadística y Censos. (2026, 24 de marzo). *Acta Nro. 005: Negociación* (EC-INEC-533831-CS-INDV). <https://www.ecuadorencifras.gob.ec/documentos/web-inec/Adquisiciones/Procesos_adquisiciones_Banco_Mundial/2026/enemdu-enciet-533831/48_Acta_005.pdf>

##### Otras fuentes institucionales (comparaciones internacionales)

[13] Departamento Administrativo Nacional de Estadística. (2022, 11 de febrero). *Nuevo enfoque conceptual y metodológico Gran Encuesta Integrada de Hogares (GEIH)* \[Comunicado de prensa\]. <https://www.dane.gov.co/files/investigaciones/fichas/empleo/Comunicado_prensa_nuevo_enfoque_GEIH.pdf>

[14] Departamento Administrativo Nacional de Estadística. (2024, noviembre). *Desafíos y métodos aplicados para realizar el empalme de la GEIH en los indicadores de mercado laboral, pobreza y desigualdad* \[Presentación\]. Comisión Económica para América Latina y el Caribe. <https://www.cepal.org/sites/default/files/presentations/desafios-metodos-empalme-geih_dane_ericson_osorio.pdf>

[15] Statistics Canada. (2025, 24 de enero). *The 2025 revisions of the Labour Force Survey (LFS)* (Catálogo n.º 71F0031X). <https://www150.statcan.gc.ca/n1/pub/71f0031x/71f0031x2025001-eng.htm>

[16] U.S. Bureau of Labor Statistics. (2026). *Adjustments to household survey population estimates in January 2026*. <https://www.bls.gov/web/empsit/cps-pop-control-adjustments.pdf>

[17] Office for National Statistics. (2023, 2 de noviembre). *Labour Force Survey: Planned improvements and its reintroduction*. <https://www.ons.gov.uk/employmentandlabourmarket/peopleinwork/employmentandemployeetypes/methodologies/labourforcesurveyplannedimprovementsanditsreintroduction>

[25] International Labour Office. (2023). *Resolution II: Resolution to amend the 19th ICLS resolution concerning statistics of work, employment and labour underutilization* (ICLS/21/2023/RES. II). Organización Internacional del Trabajo. <https://www.ilo.org/sites/default/files/wcmsp5/groups/public/@dgreports/@stat/documents/normativeinstrument/wcms_230304.pdf>

##### Prensa y redes sociales

[2] González, P. (2026, 11 de agosto). El INEC lleva 20 días de retraso en la publicación de los datos de empleo de junio. *Primicias*. <https://www.primicias.ec/economia/inec-retraso-publicacion-datos-empleo-desempleo-junio-trimestral-pobreza-enemdu-130008/>

[4] Acosta-Burneo, A. \[@ALBERTOACOSTAB\]. (2026, 2 de septiembre). *ECUADOR SE QUEDÓ SIN DATOS DE EMPLEO... Desde JUNIO, el #INEC mantiene pendientes TRES publicaciones de la ENEMDU. Lo más* \[Publicación\]. X. <https://x.com/ALBERTOACOSTAB/status/2095108977986334795>

[5] CORDES Ecuador \[@CORDES\_Ecuador\]. (2026, 23 de septiembre). *Por tercer mes consecutivo, el INEC no publicó el informe de la encuesta de empleo. Además, no publicará hasta diciembre* \[Publicación\]. X. <https://x.com/CORDES_Ecuador/status/2102881373883400202>

[6] Farfán Endara, C. (2026, 27 de marzo). CNE adelanta elecciones seccionales en Ecuador: comicios se realizarán el 29 de noviembre de 2026. *Vistazo*. <https://www.vistazo.com/politica/nacional/2026-03-27-consejo-nacional-electoral-adelanta-elecciones-seccionales-cpccs-AI10812828>

[7] Redacción Radio Pichincha. (2026, 19 de agosto). Seccionales 2026: esta es la lista de candidatos inscritos para las alcaldías de Quito y Guayaquil, y las prefecturas de Pichincha y Guayas. *Radio Pichincha*. <https://www.radiopichincha.com/quito-guayaquil-conozca-candidatos-definidos-adn-pse-psc-rc-otras-organizaciones-alcaldias-prefecturas/>

[8] Redacción Gestión. (2026, 14 de septiembre). ¿Cuál será el costo a largo plazo para el Ecuador de no contar con estadísticas de empleo y pobreza actualizadas? *Revista Gestión*. <https://www.primicias.ec/revistagestion/analisis/sera-costo-plazo-ecuador-contar-estadisticas-empleo-pobreza-actualizadas-132439/>

[9] Murillo Mojica, O. F. (2026, 24 de mayo). Las claves del discurso de Daniel Noboa en el informe a la Nación 2026. *Extra*. <https://www.extra.ec/noticia/politica/claves-discurso-daniel-noboa-informe-nacion-2026-154375.html>

[10] Redacción Primicias. (2026, 3 de octubre). INEC publicará en diciembre los resultados de empleo y desempleo del período junio-octubre. *Primicias*. <https://www.primicias.ec/economia/inec-empleo-desempleo-subempleo-pobreza-enemdu-134062/>

[19] Redacción Primicias. (2023, 15 de enero). El censo poblacional, entre críticas, dudas técnicas y retrasos. *Primicias*. <https://primicias.ec/noticias/sociedad/censo-poblacional-aprietos-extension-ecuador>

[20] Redacción Primicias. (2024, 19 de febrero). INEC ajusta las cifras del Censo: Ecuador tiene 17,7 millones de habitantes. *Primicias*. <https://primicias.ec/noticias/sociedad/censo-ecuador/inec-ecuador-habitantes-censo>

[21] González, P. (2026, 27 de agosto). Informe de Contraloría ya revelaba inconsistencias en los datos del Censo 2022 antes de que lo haga una consultoría de la ONU. *Primicias*. <https://www.primicias.ec/economia/informe-contraloria-inconsistencias-bases-datos-censo2022-inec-onu-131104/>

[22] González, P. (2026, 25 de agosto). Censo 2022 en Ecuador: una consultoría de la ONU detecta distorsiones en sus resultados, incluso los de empleo. *Primicias*. <https://www.primicias.ec/economia/censo2022-inec-mercado-laboral-empleo-desempleo-pobreza-ecuador-consultoria-onu-130718/>

##### Software

[33] Figueroa, L., y Sánchez Pazmiño, D. (2026). *EcuDataMCP* \[Software\]. GitHub. <https://github.com/DweskZ/EcuDataMCP>

#### Cómo se hizo

Las fuentes se revisaron a mano. Para buscar documentos (boletines, calendarios, contratos e informes) se usó [EcuDataMCP](https://github.com/DweskZ/EcuDataMCP), un servidor de código abierto que conecta asistentes de inteligencia artificial con fuentes oficiales de Ecuador. La herramienta ayudó a encontrar las fuentes; la lectura, la verificación y el análisis los hizo el autor.

#### Licencia

El código (`R/`) se publica bajo licencia MIT. El texto del artículo y las figuras se publican bajo [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.es). Los detalles están en [LICENSE](LICENSE). Los documentos de `data/raw/` son del INEC y conservan sus propias condiciones.
