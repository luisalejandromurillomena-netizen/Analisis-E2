-- Indicador 1: Conteo de victimas mortales en siniestros viales en Medellin (2024) por condicion de la victima.
-- Una fila = una victima mortal por evento de transporte en Antioquia · Llave: id_caso.
-- H1 Una fila por llave: si la llave se repite, se queda la primera segun id_fila.
WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY id_caso
      ORDER BY id_fila
    ) AS n_copia
  FROM `estudia-datos-515120.staging.stg_s65h_7665`
)
SELECT
  condicion_victima AS grupo,
  COUNT(*) AS filas_que_entran,
  COUNT(*) AS indicador
FROM una_por_llave
WHERE n_copia = 1
  AND cod_municipio = '05001'
  AND anio = 2024
GROUP BY condicion_victima
ORDER BY indicador DESC, grupo;