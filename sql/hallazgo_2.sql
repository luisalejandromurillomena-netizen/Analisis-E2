-- Hallazgo 2: Indice de vulnerabilidad en Medellin (2015 vs 2024).
-- Proporcion de victimas de alta vulnerabilidad (Peaton, Bicicleta o Motocicleta) sobre el total con condicion/medio conocido.
WITH clasificado AS (
  SELECT
    anio,
    CASE
      WHEN condicion_victima = 'Peatón'
        OR medio_transporte IN ('Motocicleta', 'Bicicleta') THEN 1
      WHEN condicion_victima IS NOT NULL OR medio_transporte IS NOT NULL THEN 0
      ELSE NULL
    END AS alta_vulnerabilidad
  FROM `estudia-datos-515120.mart.fct_victimas_transito`
  WHERE cod_municipio = '05001'
    AND anio IN (2015, 2024)
),
anual AS (
  SELECT
    anio,
    COUNTIF(alta_vulnerabilidad = 1) AS victimas_vulnerables,
    COUNT(alta_vulnerabilidad) AS total_clasificadas,
    ROUND(100 * COUNTIF(alta_vulnerabilidad = 1) / COUNT(alta_vulnerabilidad), 1) AS indice_vulnerabilidad_pct
  FROM clasificado
  GROUP BY anio
)
SELECT
  MAX(IF(anio = 2015, victimas_vulnerables, NULL)) AS vulnerables_2015,
  MAX(IF(anio = 2015, total_clasificadas, NULL)) AS total_2015,
  MAX(IF(anio = 2015, indice_vulnerabilidad_pct, NULL)) AS indice_2015_pct,
  MAX(IF(anio = 2024, victimas_vulnerables, NULL)) AS vulnerables_2024,
  MAX(IF(anio = 2024, total_clasificadas, NULL)) AS total_2024,
  MAX(IF(anio = 2024, indice_vulnerabilidad_pct, NULL)) AS indice_2024_pct,
  ROUND(
    MAX(IF(anio = 2024, indice_vulnerabilidad_pct, NULL)) -
    MAX(IF(anio = 2015, indice_vulnerabilidad_pct, NULL)),
    1
  ) AS cambio_puntos_pct
FROM anual;
