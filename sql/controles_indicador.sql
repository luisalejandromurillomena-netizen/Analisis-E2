-- Controles del indicador 1
WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY id_caso
      ORDER BY id_fila
    ) AS n_copia
  FROM `estudia-datos-515120.staging.stg_s65h_7665`
)
SELECT '01 filas en el staging' AS control, COUNT(*) AS valor FROM una_por_llave
UNION ALL SELECT '02 llaves distintas',
  COUNT(DISTINCT FORMAT('%t', (id_caso))) FROM una_por_llave
UNION ALL SELECT '03 filas con n_copia = 1', COUNTIF(n_copia = 1) FROM una_por_llave
UNION ALL SELECT '04 filas que entran al indicador',
  COUNTIF(n_copia = 1 AND cod_municipio = '05001' AND anio = 2024) FROM una_por_llave
ORDER BY control;
