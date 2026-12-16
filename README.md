# Mortalidad vial en Medellín (2015–2024)

- **Para quién:** Secretaría de Movilidad de Medellín (planeación y control operativo vial).
- **Pregunta:** ¿Cómo cambió el número anual de víctimas mortales por eventos de transporte en Medellín entre 2015 y 2024 (años completos) y qué proporción corresponde a actores viales de alta vulnerabilidad?
- **Datos:** Medicina Legal / datos.gov.co (s65h-7665): 9.756 filas en Antioquia (122 municipios, 2015–2024).
- **Hallazgo:** En Medellín, las víctimas mortales pasaron de 277 en 2015 a 328 en 2024 (+18,4 %), y el índice de vulnerabilidad pasó de 94,6 % en 2015 a 94,5 % en 2024.
- **Límite:** Solo registra víctimas mortales; no dice causas del siniestro, culpabilidad ni tasas por parque automotor.

## 1. El problema

| Campo | Respuesta |
| :--- | :--- |
| Usuario y decisión | Secretaría de Movilidad de Medellín: decide cada año dónde priorizar control operativo, pacificación vial y campañas preventivas. |
| Pregunta | ¿Cuántas víctimas mortales por eventos de transporte ocurrieron en Medellín por año completo (2015–2024) y qué porcentaje corresponde a actores viales sin carrocería? |
| No vamos a construir | Alertas en tiempo real, modelos predictivos individuales, culpabilidad legal ni mapas exactos por intersección. |

## 2. La fuente

| Campo | Respuesta |
| :--- | :--- |
| Fuente | Registros de muertes por eventos de transporte (datos.gov.co, código s65h-7665, API https://www.datos.gov.co/resource/s65h-7665.json). |
| Una fila es | Una víctima mortal registrada por evento de transporte (122 municipios de Antioquia; 05001 es Medellín). |
| Llave | id_caso (9.756 filas y 9.756 llaves distintas en la carga). |
| Actualización | Cierre estadístico anual en datos.gov.co (serie 2015–2024, 10 años completos de 12 meses). |
| Cifra de control | Esperadas 9.756 = traídas 9.756 (conteos.csv). |

## 3. Cómo repetirlo

En Cloud Shell, dentro del repositorio:

- cp .env.example .env
- python3 extraer.py
- python3 preparar_carga.py
- bq load --replace --source_format=NEWLINE_DELIMITED_JSON bruto.s65h_7665 data/bq/s65h_7665.ndjson data/bq/s65h_7665_esquema.json
- bq query --use_legacy_sql=false < sql/stg_s65h_7665.sql
- bq query --use_legacy_sql=false < sql/controles_stg.sql
- bq query --use_legacy_sql=false < sql/hallazgo_1.sql
- bq query --use_legacy_sql=false < sql/hallazgo_2.sql

Qué debería salir: conteos.csv con esperadas = traídas = 9.756; 9.756 filas en bruto, staging y hecho; 122 municipios; en Medellín, 277 a 328 (+18,4 %) y vulnerabilidad 94,6 % a 94,5 %.

## 4. La cadena

API (datos.gov.co) -> data/raw -> bruto.s65h_7665 -> staging.stg_s65h_7665 -> mart.fct_victimas_transito y mart.dim_municipio -> sql/.

| Capa | Tabla | Filas | Archivo |
| :--- | :--- | :--- | :--- |
| Bruto | bruto.s65h_7665 | 9.756 | preparar_carga.py |
| Staging | staging.stg_s65h_7665 | 9.756 | sql/stg_s65h_7665.sql |
| Hecho | mart.fct_victimas_transito | 9.756 | sql/fct_victimas_transito.sql |
| Dimensión | mart.dim_municipio | 122 | sql/dim_municipio.sql |

## 5. Calidad

| Control | Esperado | De dónde sale | Salió | Estado |
| :--- | :--- | :--- | :--- | :--- |
| Completitud sin id_caso | 0 | Llave en el hecho | 0 | OK |
| Unicidad (id_caso) | 0 | Regla H1 | 0 | OK |
| Consistencia (bruto - staging) | 0 | Staging no filtra | 0 | OK |
| Oportunidad (meses) | <= 24 | Cierre anual fuente | 24 | OK |

- Lo vi fallar: Al probar unicidad por cod_municipio en vez de id_caso dio mayor que 0 (REVISAR); al volver a id_caso dio 0 (OK).
- Límites: Faltantes reales en la fuente (rango_hora con 3.398 nulos, medio_transporte con 414, condicion_victima con 404 en Antioquia).

## 6. Conclusión

- Hallazgo 1 (sql/hallazgo_1.sql): En Medellín (05001), entre 2015 y 2024, las víctimas mortales pasaron de 277 a 328 (+51, +18,4 %).
- Hallazgo 2 (sql/hallazgo_2.sql): En Medellín, entre 2015 y 2024, el índice de vulnerabilidad pasó de 94,6 % (261/276) a 94,5 % (309/327), -0,1 puntos porcentuales.
- ¿Cuánto confiar? Conteo con variación normal y proporción con intervalo al 95 % en sql/confianza_hallazgos.sql. Los intervalos se superponen: la proporción se mantiene estable (~94,5 %) mientras el total subió +18,4 %.
- Lo que no dice: Causas del siniestro, culpabilidad ni tasas por parque automotor.
- Recomendación: Para la Secretaría de Movilidad de Medellín, priorizar control y pacificación vial enfocada en motociclistas y peatones porque son ~94,5 % de los fallecidos y el total subió 18,4 %. Antes de decidir por corredor, verificar tasas por parque automotor y datos de lesionados.

## 7. Qué sigue

- Mejora siguiente: Calcular tasas por población y parque automotor.
- Lo que no alcanzamos: Automatización programada periódica.

### Datos, permisos y reglas del repositorio
Datos públicos de datos.gov.co (sin datos personales, Ley 1581). No se suben .env ni data/ (ver .gitignore).

## Anexo: el camino del curso

Estadísticas de muertes viales en Colombia.

Equipo E2 · Análisis de Datos Intermedio · Estud-IA (Capa 2)

## Brief v1

| Campo | Respuesta |
|---|---|
| Usuario y decisión | Gerencia de Seguridad Vial de la Gobernación de Antioquia, decide la focalización de operativos de control vial (alcoholemia, velocidad, uso de casco), priorización de infraestructura segura (pasos peatonales, ilumicación, señalización) y diseño de campañas preventivas dirigidas a los actores más vulnerables. Cada cuanto: Estratégico/presupuestal (anual): para asignar recursos de infraestructura y planes locales de seguridad vial tras el cierre estadístico anual de Medicina Legal. |
| Pregunta | ¿Cuales son los perfiles demográficos, geográficos y circunstanciales más recurrentes en las muertes por eventos de transporte en Antioquia? |
| Fuente con API |[ Enlace al endpoint (…/resource/xxxx-xxxx.json)](https://www.datos.gov.co/resource/s65h-7665.json) |
| Qué representa una fila | Un registro individual consolidado de una muerte por evento de transporte en el país. |
| Campo que la identifica | id|
| Cada cuánto se actualiza |Anual. |
| Dato a confirmar |El año esta como texto, convertir formato |
| Tres indicadores | 1.Total de muertes por año y municipio· 2.Vulnerabilidad por condición de la víctima · 3.Índice de peligrosidad nocturna y de fin de semana |
| Terminó bien si… | Se logra consultar la API exitosamente, entender la estructura de las variables y utilizarlas para generar análisis claros sobre la siniestralidad vial. |
| No vamos a construir | Un sistema de monitore o alertas en tiempo real, un modelo predictivo de accidentes individuales o culpabilidad legal, un mapa exacto georreferenciado por dirección o intersección. |

## Contrato de datos

- Una fila es: Cada fila es un accidente. 
- La identifica: un id único. 
- Si llega una fila repetida: Debemos eliminarla porque sería un accidente suplicado. 
- Si falta un campo: Lo dejaremos en null. 

## Bitácora de decisiones

| Fecha | Decisión | Por qué |
|19/11/2026| Filtrar por Antioquia | Dado que el volumen de datos a nivel de Colombia es grande, entonces respondió a una cuestión de eficiencia |
| | | |

## Reglas del repositorio

- Es público: nada de datos personales, contraseñas, tokens ni llaves.
- Las credenciales van en un archivo `.env`, que Git ignora (ver `.gitignore`). `.env.example` muestra qué variables hacen falta, sin valores.
- Cada commit explica en su mensaje qué se decidió y por qué.

## Carga y staging

- Tabla en bruto: `bruto.s65h_7665` (9.756 filas, 43 columnas cargadas como texto desde Socrata).
- Vista en staging: `staging.stg_s65h_7665` (`sql/stg_s65h_7665.sql`).
- Una fila = una víctima (no un accidente: la fuente no trae identificador de accidente).
- El bruto trae todas las condiciones de la víctima (conductor, peatón, pasajero), no solo peatones.

### Reglas

- T1 Tipos: año e id a entero, mes de texto a número 1-12, código DANE a 5 dígitos.
- T2 Catálogo: 9 municipios tenían dos nombres (ej. Itagui/Itagüí); queda uno por código.
- T3 «Sin información», en cualquier mayúscula, pasa a nulo.
- T4 Día y hora en un solo formato (minúsculas, sin paréntesis).

### Cifras de control (`sql/controles_stg.sql`)

| Control | Bruto | Staging | ¿Es lo esperado? |
|---|---|---|---|---|
| Filas | 9.756 | 9.756 | Sí: el staging no quita filas |
| Municipios distintos (T2) | 131 | 122 | Sí: coincide con los 122 códigos DANE distintos |
| Año sin convertir (T1) | — | 0 | Sí: los 10 años (2015-2024) son numéricos |
| Mes sin convertir (T1) | — | 1 | Sí: 1 fila traía «Sin información» |
| Hora nula (T3) | — | 3.398 | Sí: filas que decían «Sin información» (34,8 %) |
| Condición de la víctima nula (T3) | — | 404 | Sí: filas que decían «Sin información» |
| Medio de transporte nulo (T3) | — | 414 | Sí: filas que decían «Sin información» |

### Decisiones

- No se pasan al staging las columnas con un solo valor (departamento, manera de muerte, localidad) ni las de orientación sexual, identidad de género y pueblo indígena: «No había sido implementada» en todas las filas 2015-2021 significa que no se preguntaba, no que se desconoce.
- «No aplica» se conserva: dice algo distinto a «no sé».

### Diccionario de columnas

| Columna en el staging | Viene de (bruto) | Regla |
|---|---|---|
| `id_fila` | `socrata_id` | Sin cambio |
| `id_caso` | `id` | T1: texto a entero |
| `anio` | `a_o_del_hecho` | T1: texto a entero |
| `mes_num` | `mes_del_hecho` | T1: nombre del mes a número |
| `dia_semana` | `dia_del_hecho` | T3, T4 |
| `rango_hora` | `rango_de_hora_del_hecho_x_3_horas` | T3, T4 |
| `cod_municipio` | `codigo_dane_municipio` | T1: completa a 5 dígitos |
| `municipio` | `municipio_del_hecho_dane` | T2: un nombre por código |
| `sexo` | `sexo_de_la_victima` | Sin cambio |
| `ciclo_vital` | `ciclo_vital` | Sin cambio |
| `grupo_edad` | `grupo_de_edad_quinquenal` | Sin cambio |
| `condicion_victima` | `condicion_de_la_victima_at` | T3 |
| `medio_transporte` | `medio_de_desplazamiento_o_transporte` | T3 |
| `clase_accidente` | `clase_o_tipo_de_accidente_de_transporte` | Sin cambio |
| `zona` | `zona_del_hecho` | T3 |
| `archivo_origen` | `archivo_origen` | Sin cambio (trazabilidad) |

## Mi consulta en 3 respuestas (S4)
Consulta: sql/stg_s65h_7665.sql
1. ¿Por qué en los controles de staging aparecen 9.756 filas tanto en bruto como en staging y 0 registros sin convertir en `anio`?
Respuesta: Porque la capa de staging estandariza y limpia sin filtrar ni eliminar registros, conservando las 9.756 filas originales. Que `anio` tenga 0 registros sin convertir indica que las 10 anualidades (2015-2024) en `a_o_del_hecho` son numéricas y pasaron a entero sin fallos, mientras que en `mes_num` queda 1 registro sin convertir porque venía como «Sin información».
2. ¿Por qué se aplicó la regla T3 para pasar «Sin información» a nulo en columnas como `medio_transporte` (414 nulos), `condicion_victima` (404 nulos) y `rango_hora` (3.398 nulos)?
Respuesta: Porque «Sin información» (en cualquier mayúscula) indica ausencia o desconocimiento del dato, no una categoría válida. Convertir esos casos a nulo evita inflar categorías falsas y permite identificar con precisión los faltantes reales en SQL (`medio_transporte` con 414 nulos, `condicion_victima` con 404 y `rango_hora` con 3.398, equivalentes al 34,8 % del total).
3. ¿Qué pasaría si quitamos la regla T1 o si en una próxima carga llegan valores no numéricos en `a_o_del_hecho` o `id`?
Respuesta: Si quitamos T1, campos como `anio`, `id_caso` y `mes_num` quedarían en formatos menos limpios o inconsistentes para ordenar, cruzar o filtrar, y los códigos municipales no quedarían estandarizados a 5 dígitos. Si en una futura carga llegan valores no numéricos en un campo entero, la conversión segura evita que todo el proceso falle y deja esos casos visibles para revisarlos en los controles.
## Mi indicador (S6)

- **Pregunta:** ¿Cuántas víctimas mortales por siniestros de tránsito ocurrieron en Medellín en 2024 según la condición de la víctima?
- **Indicador 1:** Conteo de víctimas mortales en `staging.stg_s65h_7665` para Medellín (`cod_municipio = '05001'`) en `2024`, agrupado por `condicion_victima`.
- **Una fila del staging =** una víctima mortal por evento de transporte en Antioquia (`9.756` filas y `9.756` llaves distintas) · **Llave:** `id_caso`.
- **H1:** Si una llave se repite, se queda la primera fila ordenada por `id_fila` (`ROW_NUMBER() OVER (PARTITION BY id_caso ORDER BY id_fila) = 1`). Hoy `filas del staging − llaves distintas = 9.756 − 9.756 = 0`: H1 no quita ninguna fila y queda como protección por si una próxima carga trae llaves repetidas.

| Control | Esperaba | Salió | ¿Cuadra? |
|---|---|---|---|
| Filas del staging − llaves distintas (filas que quita H1) | `0` (`9.756 − 9.756`) | `0` (`9.756 − 9.756`) | Sí: hoy no hay duplicados y H1 queda como protección |
| Filas que entran al indicador (Medellín, 2024) | `328` (conteo directo en API Socrata `$where` municipio Medellín `05001` y año `2024` / tabla `bruto.s65h_7665`) | `328` | Sí |

**Resultado (`sql/indicador_1.sql`):**

| Condición de la víctima (`grupo`) | Filas que entran | Indicador (víctimas) |
|---|---:|---:|
| Conductor | 162 | 162 |
| Peatón | 131 | 131 |
| Pasajero | 34 | 34 |
| Sin información | 1 | 1 |
| **Total Medellín 2024** | **328** | **328** |

## Mi hecho (S6)

- **Una fila de `mart.fct_victimas_transito` =** una víctima mortal por evento de transporte en Antioquia (`9.756` filas, `9.756` llaves).
- **Por qué tabla y no vista:** Se materializó como tabla (`CREATE OR REPLACE TABLE`) para fijar una foto reproducible del modelo y reducir costo y tiempo de lectura en consultas analíticas, asumiendo que debe volver a ejecutarse cuando cambie `staging`.
- **Filas del staging → filas del hecho:** `9.756 → 9.756`.
- **El indicador desde el hecho (`sql/indicador_1_desde_hecho.sql`) = el de la consulta:** Sí (`328` víctimas en Medellín en 2024: Conductor `162`, Peatón `131`, Pasajero `34`, Sin información `1`).

## Mis controles (S7)

| Control | Esperado | De dónde sale | Salió | Estado |
|---|---|---|---|---|
| Completitud: filas del hecho sin `id_caso` | `0` | Llave primaria del evento/víctima en el hecho | `0` | OK |
| Unicidad: llaves repetidas en el hecho | `0` | Regla H1 de una fila por llave (`S6`) | `0` | OK |
| Consistencia: bruto − staging | `0` | Staging estandariza sin eliminar filas (`9.756 − 9.756`) | `0` | OK |
| Oportunidad: meses desde el último periodo | `<= 24` | Cierre estadístico anual de Medicina Legal en `datos.gov.co` | `24` | OK |

- **Lo vi fallar:** Probé contar unicidad usando `cod_municipio` en lugar de `id_caso` en el control 2 y el estado pasó a `REVISAR` (valor mayor que `0`); luego restauré `id_caso` y volvió a `OK`.

## Modelo (S7)

- **Una fila de `mart.dim_municipio` =** un municipio de Antioquia registrado en los eventos de transporte (`122` filas).
- **Clave y regla:** `cod_municipio` (código DANE estandarizado a 5 dígitos con un único nombre oficial por código según las reglas T1 y T2 del staging).

| Control del mart (`sql/controles_mart.sql`) | Esperado | Salió | ¿Es lo esperado? |
|---|---|---|---|
| `01` Filas en el hecho | `9.756` | `9.756` | Sí |
| `02` Claves repetidas en la dimensión | `0` | `0` | Sí |
| `03` Filas del hecho sin dimensión | `0` | `0` | Sí |
| `04` Filas después del JOIN | `9.756` | `9.756` | Sí: el JOIN no multiplica filas |
| `05` Víctimas (conteo) antes del JOIN | `9.756` | `9.756` | Sí |
| `06` Víctimas (conteo) después del JOIN | `9.756` | `9.756` | Sí: el JOIN conserva el total |

- **El indicador desde el mart (`sql/indicador_1_mart.sql`) = el de la S6:** Sí (`328` víctimas en Medellín en `2024`: Conductor `162`, Peatón `131`, Pasajero `34`, Sin información `1`, trayendo el atributo `municipio` desde `mart.dim_municipio`).
