# Ficha de datos y métodos

## Fuentes

- INEC, ENEMDU, *Tabulados de mercado laboral, noviembre de 2026*, publicado el 20 de diciembre de 2026. Hojas "1. Poblaciones", "2. Tasas" y "4. Sectorización del Empleo", total nacional.
- INEC, ENEMDU, bases de datos abiertos (CSV) de personas, junio a noviembre de 2025 y de 2026. Las URL de 2025 terminan en `_CSV.zip` y las de 2026 en `_CSV_FINAL.zip`.
- Salario básico unificado: USD 470 en 2025 y USD 482 en 2026 (Acuerdo Ministerial MDT-2025-195).

## Gráfico 1. Desempleo

Tasas nacionales mensuales de la hoja "2. Tasas", de enero de 2025 a noviembre de 2026. El sombreado marca los meses publicados el 20 de diciembre de 2026.

## Intervalos de confianza de 2026 (gráficos 1 y 5)

`00_estimate_intervalos_2026.R` estima con `srvyr` la tasa de desempleo (condact 7 y 8) y la de empleo adecuado (condact 1) sobre la PEA (condact 1 a 8) de cada mes de enero a noviembre de 2026, con `survey_mean(vartype = "ci")`. El diseño usa `ids = upm`, `strata = estrato` y `weights = fexp`, con la UPM y el estrato separados por mes, porque cada mes es una muestra propia. Las tasas puntuales coinciden con las del tabulado. Ejemplo: empleo adecuado de noviembre de 2026, 41,29 % (37,55 % a 45,03 %).

## Gráfico 2. Empleo por sector

El empleo de cada sector es su participación en la hoja 4 multiplicada por el empleo total del mismo mes (hoja 1). Para cada mes *t*:

aporte del sector *s* = 100 × (empleo de *s* en *t* − empleo de *s* en *t* − 12) / empleo total en *t* − 12

Los cuatro aportes suman el crecimiento interanual del empleo total. Ejemplo, noviembre de 2026: el sector informal pasó de 4.592.056 a 4.362.830 personas, un cambio de −229.226 sobre un empleo total de 8.595.647 en noviembre de 2025, es decir, −2,7 puntos.

## Gráfico 3. Ingresos

- Población: personas con empleo (`empleo == 1`) con ingreso laboral reportado (`ingrl`). Los códigos −1 (pérdidas) y 999999 (no informa) quedan como faltantes. Los trabajadores no remunerados no tienen ingreso en la base; los ocupados con ingreso son cerca del 89 % cada mes.
- Diseño: `as_survey_design(ids = upm, strata = estrato, weights = fexp, nest = TRUE)`, una estimación por mes; las UPM solas en su estrato usan `survey.lonely.psu = "adjust"`.
- Estadísticos: mediana del ingreso laboral (`survey_median`) y porcentaje con ingreso menor al SBU del año (`survey_mean`), con errores estándar. Las barras del gráfico son intervalos de 95 % (± 1,96 errores estándar).
- Sector: `secemp` 1 = formal, 2 = informal, 3 y 4 = otros (servicio doméstico y no clasificado).

## Salto de noviembre y gráfico 4

La tasa de empleo adecuado es *A / PEA*, con *A* las personas con empleo adecuado. El salto entre un mes de comparación (0) y noviembre de 2026 (1) se separa en dos partes con la PEA del mes de comparación:

- efecto del numerador = 100 · *A*₁ / PEA₀ − 100 · *A*₀ / PEA₀;
- efecto del denominador = 100 · *A*₁ / PEA₁ − 100 · *A*₁ / PEA₀.

Ejemplo, noviembre de 2025 a noviembre de 2026: la tasa pasa de 36,32 % a 41,29 % (+4,97 puntos). Con la PEA de noviembre de 2025, el empleo adecuado de noviembre de 2026 daría 40,27 %: +3,95 puntos vienen del numerador y +1,02 del denominador. Las poblaciones salen de la hoja "1. Poblaciones" del tabulado.

`08_estimate_salto_detalle.R` revisa dónde aparece el salto de octubre a noviembre de 2026:

- personas con empleo adecuado por categoría de ocupación (p42) y por rama (rama1), y ocupados por rama;
- personas por condición de actividad y parte de los ocupados con 40 horas o más (p51a);
- la tasa nacional de cada mes con el peso de cada provincia fijo en su promedio de junio a noviembre de 2025 y 2026, porque la ENEMDU mensual solo es representativa a nivel nacional y por área (36,6 % en octubre y 42,4 % en noviembre de 2026);
- errores estándar de la tasa de octubre de 2026 (1,74 puntos), noviembre de 2026 (1,91) y noviembre de 2025 (2,26). Como los meses son muestras distintas, el error de una diferencia es la raíz de la suma de las varianzas: 2,6 puntos para octubre a noviembre y 3,0 para noviembre a noviembre;
- tasas por trimestre móvil (tres meses juntos, con el factor dividido para tres): 35,8 % de agosto a octubre de 2026, 37,3 % de septiembre a noviembre de 2026 y 36,9 % de septiembre a noviembre de 2025.

El gráfico 4 cuenta a los ocupados con ingreso laboral reportado por tramo (menos de 200, 200 a 399, 400 a 481, 482 a 599, 600 a 799 y 800 dólares o más) en noviembre de 2025, octubre de 2026 y noviembre de 2026, con `survey_total` y el mismo diseño del gráfico 3. El corte de 482 dólares es el SBU de 2026 en los tres meses.

## Proyecciones de población

Los totales de calibración de la ENEMDU están en el Anexo 1 de cada documento de diseño muestral (8 celdas: área × sexo × menor o mayor de 15 años). En noviembre de 2026 suman 19.221.881 personas, con 28,9 % de menores de 15 años y 68,2 % de población urbana. La proyección del INEC con el censo de 2022 (Revisión 2024, tabla 1.2, al 30 de junio de 2026) da 18.243.816 personas y 4.384.261 menores de 15 años (24,0 %).

## Comprobaciones hechas al construirlo

- El empleo total ponderado de los microdatos coincide con el del tabulado en los seis meses de 2026 (por ejemplo, 8.429.898 en noviembre).
- Las cifras de mayo de 2025 y mayo de 2026 son iguales en el tabulado de mayo y en el de noviembre de 2026.
- El documento de diseño muestral de noviembre de 2026 mantiene el marco de 2010, igual que los de mayo y junio.
