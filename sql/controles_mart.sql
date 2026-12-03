WITH unido AS (
  SELECT
    f.id_caso,
    d.cod_municipio AS clave_dim
  FROM `estudia-datos-515120.mart.fct_victimas_transito` AS f
  LEFT JOIN `estudia-datos-515120.mart.dim_municipio` AS d
    ON d.cod_municipio = f.cod_municipio
)
SELECT '01 filas en el hecho' AS control, COUNT(*) AS valor
FROM `estudia-datos-515120.mart.fct_victimas_transito`
UNION ALL
SELECT '02 claves repetidas en la dimension', COUNT(*) - COUNT(DISTINCT cod_municipio)
FROM `estudia-datos-515120.mart.dim_municipio`
UNION ALL
SELECT '03 filas del hecho sin dimension', COUNTIF(clave_dim IS NULL)
FROM unido
UNION ALL
SELECT '04 filas despues del JOIN', COUNT(*)
FROM unido
UNION ALL
SELECT '05 victimas (conteo) antes del JOIN', COUNT(id_caso)
FROM `estudia-datos-515120.mart.fct_victimas_transito`
UNION ALL
SELECT '06 victimas (conteo) despues del JOIN', COUNT(id_caso)
FROM unido
ORDER BY control;
