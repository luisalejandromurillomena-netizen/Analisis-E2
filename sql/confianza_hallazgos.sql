-- Metodo A: Conteo anual en Medellin y variacion normal 2 * SQRT(n + n_antes)
WITH conteo AS (
  SELECT anio, COUNT(*) AS n
  FROM `estudia-datos-515120.mart.fct_victimas_transito`
  WHERE cod_municipio = '05001'
  GROUP BY anio
),
cambios AS (
  SELECT anio, n, LAG(n) OVER (ORDER BY anio) AS n_antes
  FROM conteo
)
SELECT
  anio,
  n_antes,
  n,
  n - n_antes AS cambio,
  ROUND(2 * SQRT(n + n_antes)) AS variacion_normal,
  IF(ABS(n - n_antes) > 2 * SQRT(n + n_antes), 'más que lo normal', 'dentro de lo normal') AS lectura
FROM cambios
WHERE n_antes IS NOT NULL
ORDER BY anio;

-- Metodo B: Intervalo de confianza al 95% para el Indice de vulnerabilidad (2015 vs 2024)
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
g AS (
  SELECT
    anio,
    COUNTIF(alta_vulnerabilidad = 1) AS casos,
    COUNT(alta_vulnerabilidad) AS total
  FROM clasificado
  GROUP BY anio
),
p AS (
  SELECT *, casos / total AS prop
  FROM g
)
SELECT
  anio,
  casos,
  total,
  ROUND(100 * prop, 1) AS pct,
  ROUND(100 * (prop - 1.96 * SQRT(prop * (1 - prop) / total)), 1) AS ic_bajo,
  ROUND(100 * (prop + 1.96 * SQRT(prop * (1 - prop) / total)), 1) AS ic_alto
FROM p
ORDER BY anio;
