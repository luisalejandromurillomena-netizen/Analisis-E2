SELECT
  d.municipio,
  COALESCE(f.condicion_victima, 'Sin información') AS grupo,
  COUNT(*) AS filas_que_entran,
  COUNT(*) AS indicador
FROM `estudia-datos-515120.mart.fct_victimas_transito` AS f
JOIN `estudia-datos-515120.mart.dim_municipio` AS d
  ON d.cod_municipio = f.cod_municipio
WHERE f.cod_municipio = '05001'
  AND f.anio = 2024
GROUP BY d.municipio, grupo
ORDER BY indicador DESC, grupo;
