# Raw

## Propósito

Datos de los gráficos y copias de documentos de fuente, sin modificar.

## Contenido

- `grafico*.csv`: cifras compiladas a mano por el autor para cada gráfico.
- `202611_Tabulados_Mercado_Laboral_EXCEL.xlsx`: tabulados del mercado laboral del INEC (ENEMDU, hasta noviembre de 2026), tal como los publicó el INEC; descargado el 2026-12-20 de <https://www.ecuadorencifras.gob.ec/documentos/web-inec/EMPLEO/2026/Noviembre_2026/202611_Tabulados_Mercado_Laboral_EXCEL.XLSX>. Alimenta el gráfico 5.
- `202605_Tabulados_Mercado_Laboral_EXCEL.xlsx`: tabulados hasta mayo de 2026, descargado el 2026-12-16 de <https://www.ecuadorencifras.gob.ec/documentos/web-inec/EMPLEO/2026/Mayo_2026/202605_Tabulados_Mercado_Laboral_EXCEL.XLSX>. El código ya no lo lee; fue el insumo del gráfico 5 de mayo contra mayo.
- `202603_Tabulados_Mercado_Laboral_EXCEL.xlsx`: tabulados hasta marzo de 2026. El código ya no lo lee; se conserva porque fue el insumo de las primeras versiones del gráfico 5.
- `*_descargado_2026-10-07.*` y `convocatorias_inec.csv`: copias de documentos del INEC que pueden cambiar o desaparecer.

Se versiona: no hay forma de volver a descargar estos datos (ver `documentation/ficha.md`).

## Convención de nombres

`snake_case`, con el gráfico o la fuente y la fecha de descarga.
