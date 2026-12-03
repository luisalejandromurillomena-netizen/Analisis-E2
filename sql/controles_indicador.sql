-- Control de duplicados H1: filas en staging - llaves distintas
SELECT
  COUNT(*) AS filas_staging,
  COUNT(DISTINCT id_caso) AS llaves_distintas,
  COUNT(*) - COUNT(DISTINCT id_caso) AS filas_eliminadas_h1
FROM `estudia-datos-515120.staging.stg_s65h_7665`;
