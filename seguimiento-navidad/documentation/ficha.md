# Ficha de datos y métodos

## Fuentes

- INEC, ENEMDU, *Tabulados de mercado laboral, noviembre de 2026*, publicado el 20 de diciembre de 2026. Hojas "1. Poblaciones", "2. Tasas" y "4. Sectorización del Empleo", total nacional.
- INEC, ENEMDU, bases de datos abiertos (CSV) de personas, junio a noviembre de 2025 y de 2026. Las URL de 2025 terminan en `_CSV.zip` y las de 2026 en `_CSV_FINAL.zip`.
- Salario básico unificado: USD 470 en 2025 y USD 482 en 2026 (Acuerdo Ministerial MDT-2025-195).

## Gráfico 1. Desempleo y empleo adecuado

Tasas nacionales mensuales de la hoja "2. Tasas", de enero de 2025 a noviembre de 2026. El sombreado marca los meses publicados el 20 de diciembre de 2026.

## Gráfico 2. Empleo por sector

El empleo de cada sector es su participación en la hoja 4 multiplicada por el empleo total del mismo mes (hoja 1). Para cada mes *t*:

aporte del sector *s* = 100 × (empleo de *s* en *t* − empleo de *s* en *t* − 12) / empleo total en *t* − 12

Los cuatro aportes suman el crecimiento interanual del empleo total. Ejemplo, noviembre de 2026: el sector informal pasó de 4.592.056 a 4.362.830 personas, un cambio de −229.226 sobre un empleo total de 8.595.647 en noviembre de 2025, es decir, −2,7 puntos.

## Gráfico 3. Ingresos

- Población: personas con empleo (`empleo == 1`) con ingreso laboral reportado (`ingrl`). Los códigos −1 (pérdidas) y 999999 (no informa) quedan como faltantes. Los trabajadores no remunerados no tienen ingreso en la base; los ocupados con ingreso son cerca del 89 % cada mes.
- Diseño: `as_survey_design(ids = upm, strata = estrato, weights = fexp, nest = TRUE)`, una estimación por mes; las UPM solas en su estrato usan `survey.lonely.psu = "adjust"`.
- Estadísticos: mediana del ingreso laboral (`survey_median`) y porcentaje con ingreso menor al SBU del año (`survey_mean`), con errores estándar. Las barras del gráfico son intervalos de 95 % (± 1,96 errores estándar).
- Sector: `secemp` 1 = formal, 2 = informal, 3 y 4 = otros (servicio doméstico y no clasificado).

## Comprobaciones hechas al construirlo

- El empleo total ponderado de los microdatos coincide con el del tabulado en los seis meses de 2026 (por ejemplo, 8.429.898 en noviembre).
- Las cifras de mayo de 2025 y mayo de 2026 son iguales en el tabulado de mayo y en el de noviembre de 2026.
- El documento de diseño muestral de noviembre de 2026 mantiene el marco de 2010, igual que los de mayo y junio.
