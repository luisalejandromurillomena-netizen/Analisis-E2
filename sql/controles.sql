-- Controles de calidad S7: una pregunta por dimensión.
-- Regla: si valor <= esperado, OK; si no, REVISAR.
WITH c AS (
  SELECT
    '1 Completitud: filas del hecho sin id_caso' AS control,
    COUNTIF(id_caso IS NULL) AS valor,
    0 AS esperado
  FROM `estudia-datos-515120.mart.fct_victimas_transito`

  UNION ALL
  SELECT
    '2 Unicidad: llaves repetidas en el hecho' AS control,
    COUNT(*) - COUNT(DISTINCT id_caso) AS valor,
    0 AS esperado
  FROM `estudia-datos-515120.mart.fct_victimas_transito`

  UNION ALL
  SELECT
    '3 Consistencia: filas del bruto menos filas del staging' AS control,
    (SELECT COUNT(*) FROM `estudia-datos-515120.bruto.s65h_7665`)
      - (SELECT COUNT(*) FROM `estudia-datos-515120.staging.stg_s65h_7665`) AS valor,
    0 AS esperado

  UNION ALL
  SELECT
    '4 Oportunidad: meses desde el último periodo' AS control,
    DATE_DIFF(
      CURRENT_DATE('America/Bogota'),
      MAX(DATE(anio, COALESCE(mes_num, 1), 1)),
      MONTH
    ) AS valor,
    24 AS esperado
  FROM `estudia-datos-515120.staging.stg_s65h_7665`
  WHERE anio IS NOT NULL
)
SELECT
  control,
  valor,
  esperado,
  IF(valor <= esperado, 'OK', 'REVISAR') AS estado
FROM c
ORDER BY control;
