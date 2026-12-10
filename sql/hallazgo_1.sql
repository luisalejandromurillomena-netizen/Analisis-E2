-- Hallazgo 1: Victimas mortales totales en Medellin (cod_municipio = '05001'), comparacion 2015 vs 2024.
-- Solo anos completos (12 meses).
WITH anual AS (
  SELECT
    anio,
    COUNT(DISTINCT mes_num) AS meses,
    COUNT(*) AS victimas
  FROM `estudia-datos-515120.mart.fct_victimas_transito`
  WHERE cod_municipio = '05001'
  GROUP BY anio
),
par AS (
  SELECT
    MAX(IF(anio = 2015, victimas, NULL)) AS antes,
    MAX(IF(anio = 2024, victimas, NULL)) AS despues
  FROM anual
  WHERE meses = 12
)
SELECT
  antes,
  despues,
  despues - antes AS cambio,
  ROUND(100 * (despues / antes - 1), 1) AS cambio_pct
FROM par;
