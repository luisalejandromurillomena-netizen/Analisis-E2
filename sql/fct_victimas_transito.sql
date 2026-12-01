-- Hecho victimas_transito. Granularidad: una fila = una victima mortal por evento de transporte en Antioquia.
-- Llave: id_caso.
-- H1 Una fila por llave: si la llave se repite, se queda la primera segun id_fila.

CREATE OR REPLACE TABLE `estudia-datos-515120.mart.fct_victimas_transito` AS

WITH una_por_llave AS (
  SELECT
    *,
    ROW_NUMBER() OVER (
      PARTITION BY id_caso
      ORDER BY id_fila
    ) AS n_copia,
    COUNT(*) OVER (PARTITION BY id_caso) AS filas_llave
  FROM `estudia-datos-515120.staging.stg_s65h_7665`
)

SELECT
  id_caso,
  anio,
  mes_num,
  cod_municipio,
  municipio,
  condicion_victima,
  medio_transporte,
  clase_accidente,
  zona,
  sexo,
  ciclo_vital,
  grupo_edad,
  filas_llave AS filas_en_staging,
  id_fila
FROM una_por_llave
WHERE n_copia = 1;
