# Ficha de datos y métodos

## Fuentes

- INEC, ENEMDU, *Tabulados de mercado laboral, noviembre de 2026*, publicado el 20 de diciembre de 2026. Hojas "1. Poblaciones", "2. Tasas" y "4. Sectorización del Empleo", total nacional.
- INEC, ENEMDU, *Tabulados de pobreza por ingresos, diciembre de 2025*.
- INEC, ENEMDU, bases de datos abiertos (CSV) de personas: octubre y noviembre de 2021 a 2024, junio a noviembre de 2023 y 2025, y enero a noviembre de 2026. Las URL de 2025 terminan en `_CSV.zip` y las de 2026 en `_CSV_FINAL.zip`.
- Salario básico unificado: USD 470 en 2025 y USD 482 en 2026 (Acuerdo Ministerial MDT-2025-195).

## Gráficos del artículo y recortes

| Gráfico | Script | Archivo |
|---|---|---|
| 1. Empleo adecuado por mes, 2026 frente a 2021 a 2025 | `11_plot_grafico1_adecuado_anual.R` | `outputs/graphs/grafico1` |
| 2. Ocupados por tramo de ingreso | `12_plot_grafico2_tramos.R` | `grafico2` |
| 3. Cambio de octubre a noviembre por categoría | `13_plot_grafico3_categoria.R` | `grafico3` |
| 4. Pruebas de significancia | `14_plot_grafico4_pruebas.R` | `grafico4` |
| 5. Pobreza por semestre | `15_plot_grafico5_pobreza.R` | `grafico5` |
| 6. Empleo adecuado en cinco ciudades | `16_plot_grafico6_ciudades.R` | `grafico6` |
| Recortes (fuera del texto, ver `article/recortes.md`) | `17` a `22_plot_recorte_*.R` | `recorte_*` |

La tabla 1 sale de `03_estimate_salto_noviembre.R` (`outputs/tables/descomposicion_noviembre.csv`).

## Gráfico 1. Empleo adecuado por mes

Tasas nacionales mensuales de la hoja "2. Tasas", de enero de 2021 a noviembre de 2026, con el mes en el eje horizontal y una línea por año.

## Recorte: desempleo

Tasas nacionales mensuales de la hoja "2. Tasas", de enero de 2025 a noviembre de 2026. El sombreado marca los meses publicados el 20 de diciembre de 2026.

## Intervalos de confianza de 2026

`01_estimate_intervalos_2026.R` estima con `srvyr` la tasa de desempleo (condact 7 y 8) y la de empleo adecuado (condact 1) sobre la PEA (condact 1 a 8) de cada mes de enero a noviembre de 2026, con `survey_mean(vartype = "ci")`. El diseño usa `ids = upm`, `strata = estrato` y `weights = fexp`, con la UPM y el estrato separados por mes, porque cada mes es una muestra propia. Las tasas puntuales coinciden con las del tabulado. Ejemplo: empleo adecuado de noviembre de 2026, 41,29 % (37,55 % a 45,03 %).

## Recorte: empleo por sector

El empleo de cada sector es su participación en la hoja 4 multiplicada por el empleo total del mismo mes (hoja 1). Para cada mes *t*:

aporte del sector *s* = 100 × (empleo de *s* en *t* − empleo de *s* en *t* − 12) / empleo total en *t* − 12

Los cuatro aportes suman el crecimiento interanual del empleo total. Ejemplo, noviembre de 2026: el sector informal pasó de 4.592.056 a 4.362.830 personas, un cambio de −229.226 sobre un empleo total de 8.595.647 en noviembre de 2025, es decir, −2,7 puntos.

## Ingresos (gráfico 2 y recorte de ingresos)

- Población: personas con empleo (`empleo == 1`) con ingreso laboral reportado (`ingrl`). Los códigos −1 (pérdidas) y 999999 (no informa) quedan como faltantes. Los trabajadores no remunerados no tienen ingreso en la base; los ocupados con ingreso son cerca del 89 % cada mes.
- Diseño: `as_survey_design(ids = upm, strata = estrato, weights = fexp, nest = TRUE)`, una estimación por mes; las UPM solas en su estrato usan `survey.lonely.psu = "adjust"`.
- Estadísticos: mediana del ingreso laboral (`survey_median`) y porcentaje con ingreso menor al SBU del año (`survey_mean`), con errores estándar.
- Sector: `secemp` 1 = formal, 2 = informal, 3 y 4 = otros (servicio doméstico y no clasificado).

## Salto de noviembre (tabla 1) y gráfico 2

La tasa de empleo adecuado es *A / PEA*, con *A* las personas con empleo adecuado. El salto entre un mes de comparación (0) y noviembre de 2026 (1) se separa en dos partes con la PEA del mes de comparación:

- efecto del numerador = 100 · *A*₁ / PEA₀ − 100 · *A*₀ / PEA₀;
- efecto del denominador = 100 · *A*₁ / PEA₁ − 100 · *A*₁ / PEA₀.

Ejemplo, noviembre de 2025 a noviembre de 2026: la tasa pasa de 36,32 % a 41,29 % (+4,97 puntos). Con la PEA de noviembre de 2025, el empleo adecuado de noviembre de 2026 daría 40,27 %: +3,95 puntos vienen del numerador y +1,02 del denominador. Las poblaciones salen de la hoja "1. Poblaciones" del tabulado.

`04_estimate_salto_detalle.R` revisa dónde aparece el salto de octubre a noviembre de 2026:

- personas con empleo adecuado por categoría de ocupación (p42) y por rama (rama1), y ocupados por rama;
- personas por condición de actividad y parte de los ocupados con 40 horas o más (p51a);
- la tasa nacional de cada mes con el peso de cada provincia fijo en su promedio de junio a noviembre de 2025 y 2026, porque la ENEMDU mensual solo es representativa a nivel nacional y por área (36,6 % en octubre y 42,4 % en noviembre de 2026);
- errores estándar de la tasa de octubre de 2026 (1,74 puntos), noviembre de 2026 (1,91) y noviembre de 2025 (2,26). Como los meses son muestras distintas, el error de una diferencia es la raíz de la suma de las varianzas: 2,6 puntos para octubre a noviembre y 3,0 para noviembre a noviembre;
- tasas por trimestre móvil (tres meses juntos, con el factor dividido para tres): 35,8 % de agosto a octubre de 2026, 37,3 % de septiembre a noviembre de 2026 y 36,9 % de septiembre a noviembre de 2025.

El gráfico 2 cuenta a los ocupados con ingreso laboral reportado por tramo (menos de 200, 200 a 399, 400 a 481, 482 a 599, 600 a 799 y 800 dólares o más) en noviembre de 2025, octubre de 2026 y noviembre de 2026, con `survey_total` y el mismo diseño de la sección de ingresos. El corte de 482 dólares es el SBU de 2026 en los tres meses.

`05_estimate_errores_inec.R` reproduce las pruebas de significancia de los boletines del INEC con el diseño que pide la Tabla 7 del documento de diseño muestral (`ids = upm`, `strata = estrato`, `weights = fexp`, linealización de Taylor). El cambio del desempleo entre dos años usa la raíz de la suma de las varianzas, porque son muestras distintas: junio, −0,79 puntos (error estándar 0,51) y noviembre, −0,54 (0,48), ninguno significativo. La brecha entre mujeres y hombres de noviembre de 2026 sale de `svyby` con `covmat = TRUE` y `svycontrast`: +1,11 puntos (0,55), significativa. Las tres conclusiones coinciden con las del boletín. Salida: `outputs/tables/pruebas_boletin_inec.csv`.

Los errores mensuales son grandes por el diseño: 9.016 viviendas en 1.288 UPM al mes, unas 14.000 personas en la PEA, y un coeficiente de variación del factor de expansión de 2,26. El efecto de diseño de la tasa de empleo adecuado de noviembre de 2026 es cercano a 21; el de la tasa de desempleo, cercano a 4,6.

`06_estimate_salto_anios.R` usa los microdatos de octubre y noviembre de 2021 a 2026. Para cada año calcula la tasa de empleo adecuado de los dos meses y su cambio, con el error estándar de la diferencia, y el cambio en personas con empleo adecuado por categoría de ocupación (p42) y por rama (rama1). Cambio de la tasa de octubre a noviembre: 2021, +1,74 (1,39); 2022, +1,84 (1,65); 2023, +0,95 (1,87); 2024, −1,60 (2,43); 2025, −1,09 (2,65); 2026, +6,14 (2,58). Salidas: `data/final/salto_anios.rds` y `outputs/tables/salto_anios_*.csv`. Las tasas coinciden con las del tabulado en los doce meses de 2021 a 2026 que se agregaron.

`13_plot_grafico3_categoria.R` dibuja esos cambios por categoría de ocupación en el gráfico 3 (sin tercerizado, que solo existe desde 2025), y `20_plot_recorte_rama.R`, por rama, con las diez ramas de mayor cambio en 2026. `14_plot_grafico4_pruebas.R` pone en el gráfico 4 el cambio de la tasa en tres comparaciones con su intervalo de 95 %.

`21_plot_recorte_aporte_anual.R` sigue el boceto de Amanda Palma para El Quantificador: el aporte de cada sector al crecimiento interanual del empleo en diciembre de cada año desde 2008, más noviembre de 2026 frente a noviembre de 2025. La serie sale de `01_clean_enemdu_tabulados.R` (`data/intermediate/enemdu_aporte_anual.rds`), con el mismo cálculo del recorte de empleo por sector. Los aportes de 2008 a 2025 coinciden con la tabla de su boceto; por ejemplo, 2025: formal +3,48, informal −3,75, total +0,14.

`07_estimate_pobreza_junio.R` calcula la pobreza y la pobreza extrema por ingresos de junio de 2025 y junio de 2026 con las marcas `pobreza` y `epobreza` que trae cada base, sobre las personas con marca (se dejan fuera 239 en 2025 y 172 en 2026). El diseño es `ids = upm`, `strata = estrato`, `weights = fexp`, con la UPM y el estrato separados por año. Junio de 2025 reproduce las cifras oficiales: 24,0 % de pobreza (urbana 15,7 %, rural 41,7 %) y 10,4 % de pobreza extrema. Junio de 2026: 22,6 % (urbana 14,5 %, rural 40,1 %) y 9,9 %. El cambio nacional de la pobreza es −1,3 puntos, con error estándar de 4,8. La línea implícita de 2026 está entre 92,6 y 93 dólares (el ingreso per cápita más alto marcado como pobre y el más bajo marcado como no pobre); la oficial de junio de 2025 fue 91,98.

`09_estimate_provincias.R` estima el empleo adecuado y el desempleo por provincia juntando junio a octubre de 2025 y de 2026: cada mes entra con `fexp / 5`, y la UPM y el estrato se separan por mes. La diferencia entre años usa la raíz de la suma de las varianzas y se marca significativa si su valor absoluto supera 1,96 errores estándar. En el empleo adecuado solo Esmeraldas cambia de forma significativa (27,2 % a 21,9 %). En el desempleo bajan de forma significativa El Oro, Galápagos, Los Ríos y Cotopaxi. `22_plot_recorte_provincias.R` dibuja el recorte por provincia.

`08_estimate_pobreza_semestral.R` arma la serie semestral de pobreza y pobreza extrema desde junio de 2021 con el tabulado de pobreza de junio de 2026 (cifras e intervalos del INEC). El INEC lo publicó el 21 de diciembre de 2026, sin anuncio, en su página "Pobreza – junio 2026"; sus tasas de junio de 2026 son las mismas de `07_estimate_pobreza_junio.R`, y sus intervalos difieren en el segundo decimal. El gráfico 5 la dibuja.

`10_estimate_ciudades.R` estima el empleo adecuado y el ingreso laboral mediano de Quito, Guayaquil, Cuenca, Machala y Ambato juntando junio a octubre de 2023 y de 2026, con el mismo método de `09_estimate_provincias.R` (`fexp / 5`, UPM y estrato separados por mes). Los cambios de Cuenca (59,1 % a 65,4 %) y Machala (44,5 % a 49,1 %) son significativos al 95 %. El gráfico 6 los dibuja.

Los errores siguen el documento del INEC *ENEMDU: cálculo de errores estándar y declaración de muestras complejas* (enero de 2021), que publica su código en R: `as_survey_design(ids = upm, strata = estrato, weights = fexp, nest = TRUE)` con `survey.lonely.psu = "certainty"`, y las tasas como `survey_ratio()` sobre toda la muestra. Con noviembre de 2026, esa receta y la nuestra (`survey_mean()` sobre la PEA, `lonely.psu = "adjust"`) dan lo mismo: empleo adecuado 41,29 % con error estándar 1,908 puntos, desempleo 2,77 % con 0,299. Las pruebas de significancia siguen el documento de pruebas del mismo mes: prueba z para muestras independientes al 95 %.

## Proyecciones de población

Los totales de calibración de la ENEMDU están en el Anexo 1 de cada documento de diseño muestral (8 celdas: área × sexo × menor o mayor de 15 años). En noviembre de 2026 suman 19.221.881 personas, con 28,9 % de menores de 15 años y 68,2 % de población urbana. La proyección del INEC con el censo de 2022 (Revisión 2024, tabla 1.2, al 30 de junio de 2026) da 18.243.816 personas y 4.384.261 menores de 15 años (24,0 %).

## Comprobaciones hechas al construirlo

- El empleo total ponderado de los microdatos coincide con el del tabulado en los seis meses de 2026 (por ejemplo, 8.429.898 en noviembre).
- Las cifras de mayo de 2025 y mayo de 2026 son iguales en el tabulado de mayo y en el de noviembre de 2026.
- El documento de diseño muestral de noviembre de 2026 mantiene el marco de 2010, igual que los de mayo y junio.

`25_estimate_robustez_pesos.R` mide cuánto del salto de octubre a noviembre de 2026 depende de los factores de expansión. El sector que más aporta es la UPM 120550018203, en Quevedo: 7 viviendas y 11 personas en la PEA, 9 con empleo adecuado, cada una con un factor de 20.244, 8,9 veces la mediana de su estrato 1211; entre las 11 representan a 222.679 personas, el 2,6 % de la PEA, y aportan 1,2 de los 6,1 puntos. Sin ese sector, noviembre da 40,2 %; con los factores recortados a tres veces la mediana del estrato (y reescalados al total del mes), 40,9 %; con el mismo peso para cada persona dentro de su estrato, 39,1 %. El salto queda entre 3,7 y 6,1 puntos y es significativo en las cuatro versiones con factores (z entre 2,1 y 3,0). En los 2.993 hogares que respondieron en noviembre de 2025 y de 2026 (mismo id_hogar), la tasa pasa de 38,2 % a 39,1 %. De aquí sale la tabla 2.
