SELECT
  COALESCE(condicion_victima, 'Sin información') AS grupo,
  COUNT(*) AS filas_que_entran,
  COUNT(*) AS indicador
FROM `estudia-datos-515120.mart.fct_victimas_transito`
WHERE cod_municipio = '05001'
  AND anio = 2024
GROUP BY grupo
ORDER BY indicador DESC, grupo;
