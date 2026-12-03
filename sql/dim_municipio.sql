-- Dimensión municipio: una fila = un municipio de Antioquia con actividad en el registro.
-- Clave: cod_municipio (código DANE a 5 dígitos, no se repite; regla T1/T2 del staging).
CREATE OR REPLACE TABLE `estudia-datos-515120.mart.dim_municipio` AS
SELECT DISTINCT
  cod_municipio,
  municipio
FROM `estudia-datos-515120.staging.stg_s65h_7665`
WHERE cod_municipio IS NOT NULL;
