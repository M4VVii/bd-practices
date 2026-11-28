/*  ______________________________________________________________________________
    |                                                                            |
    |                       INSTITUTO POLITÉCNICO NACIONAL                       |
    |                        ESCUELA SUPERIOR DE CÓMPUTO                         |
    |                                                                            |
    |                  Asignatura: Bases de Datos                                |
    |                  Semestre: 2027-1 | Grupo: 3BV1                            |
    |                  Práctica N°: 3                                            |
    |                  Docente: Hurtado Avilés Gabriel                           |
    |                                                                            |
    |   TÍTULO: Del modelo EER al modelo relacional en PostgreSQL.               |
    |           Proyecto asignado: DWSismos (Ejercicio 8: Propuesta IIA).        |
    |           Issue: https://github.com/M4VVii/bd-practices/issues/2           |
    |                                                                            |
    |   ALUMNO:                                                                  |
    |    - Valencia Villanueva Adrian                                            |
    |      GitHub: M4VVii                                                        |
    |                                                                            |
    |____________________________________________________________________________|
    |                                                                            |
    |   OBJETIVO: Extender DWSismos con una constelación de 4 tablas y 1 vista   |
    |   para guardar las detecciones de actividad sísmica inusual generadas con  |
    |   Isolation Forest por celdas geográficas de 1° x 1° y mes, sin alterar    |
    |   ninguna tabla existente ni los 319,592 registros históricos.             |
    |                                                                            |
    |   USO: docker exec -i <contenedor> psql -U <usuario> -d <base> -f <archivo>|
    |____________________________________________________________________________|
*/

/*  ______________________________________________________________________________
    |                                                                            |
    |      MÓDULO 1: DDL de las nuevas tablas de IA (Ejercicios 8.1 y 8.2)       |
    |____________________________________________________________________________|
*/

BEGIN;

--  1. dim_celda (Regla 1: entidad fuerte con clave subrogada)
--  Define la unidad espacial de análisis: cuadrículas de 1° x 1° cuya
--  esquina suroeste está en (lat_min, lon_min). Uso NUMERIC exacto para
--  evitar errores de redondeo binario al comparar fronteras de celda.
CREATE TABLE IF NOT EXISTS dim_celda (
    id_celda  SERIAL,
    lat_min   NUMERIC(6,3) CONSTRAINT nn_dim_celda_lat_min NOT NULL,
    lat_max   NUMERIC(6,3) CONSTRAINT nn_dim_celda_lat_max NOT NULL,
    lon_min   NUMERIC(7,3) CONSTRAINT nn_dim_celda_lon_min NOT NULL,
    lon_max   NUMERIC(7,3) CONSTRAINT nn_dim_celda_lon_max NOT NULL,
    CONSTRAINT pk_dim_celda         PRIMARY KEY (id_celda),
    CONSTRAINT uq_dim_celda_limites UNIQUE (lat_min, lon_min),
    CONSTRAINT ck_dim_celda_lat     CHECK (lat_min >= -90  AND lat_max <= 90  AND lat_min < lat_max),
    CONSTRAINT ck_dim_celda_lon     CHECK (lon_min >= -180 AND lon_max <= 180 AND lon_min < lon_max)
);

--  2. dim_modelo_ml (Regla 1: entidad fuerte con clave subrogada)
--  Registra cada versión del modelo de aprendizaje automático junto con sus
--  hiperparámetros en formato JSONB para garantizar trazabilidad completa.
CREATE TABLE IF NOT EXISTS dim_modelo_ml (
    id_modelo   SERIAL,
    nombre      TEXT  CONSTRAINT nn_dim_modelo_ml_nombre     NOT NULL,
    version     TEXT  CONSTRAINT nn_dim_modelo_ml_version    NOT NULL,
    parametros  JSONB CONSTRAINT nn_dim_modelo_ml_parametros NOT NULL DEFAULT '{}'::jsonb,
    CONSTRAINT pk_dim_modelo_ml                PRIMARY KEY (id_modelo),
    CONSTRAINT uq_dim_modelo_ml_nombre_version UNIQUE (nombre, version),
    CONSTRAINT ck_dim_modelo_ml_nombre         CHECK (length(btrim(nombre)) > 0),
    CONSTRAINT ck_dim_modelo_ml_version        CHECK (length(btrim(version)) > 0),
    CONSTRAINT ck_dim_modelo_ml_parametros     CHECK (jsonb_typeof(parametros) = 'object')
);

--  3. fact_actividad_celda_mes (Regla 8: dependiente de dim_celda)
--  Resume los indicadores sísmicos agregados por celda y mes (solo meses con
--  actividad: n_sismos >= 1). Su PK junta id_celda + (anio, mes).
CREATE TABLE IF NOT EXISTS fact_actividad_celda_mes (
    id_celda     INTEGER      CONSTRAINT nn_fact_actividad_celda_mes_id_celda     NOT NULL,
    anio         INTEGER      CONSTRAINT nn_fact_actividad_celda_mes_anio         NOT NULL,
    mes          INTEGER      CONSTRAINT nn_fact_actividad_celda_mes_mes          NOT NULL,
    n_sismos     INTEGER      CONSTRAINT nn_fact_actividad_celda_mes_n_sismos     NOT NULL,
    mag_max      NUMERIC(4,2) CONSTRAINT nn_fact_actividad_celda_mes_mag_max      NOT NULL,
    mag_media    NUMERIC(6,4) CONSTRAINT nn_fact_actividad_celda_mes_mag_media    NOT NULL,
    prof_media   NUMERIC(8,3),                       --  Admite NULL si la fuente no reporta profundidad
    energia_log  NUMERIC(10,4) CONSTRAINT nn_fact_actividad_celda_mes_energia_log NOT NULL,
    CONSTRAINT pk_fact_actividad_celda_mes       PRIMARY KEY (id_celda, anio, mes),
    CONSTRAINT ck_fact_actividad_celda_mes_anio  CHECK (anio BETWEEN 1900 AND 2100),
    CONSTRAINT ck_fact_actividad_celda_mes_mes   CHECK (mes BETWEEN 1 AND 12),
    CONSTRAINT ck_fact_actividad_celda_mes_n     CHECK (n_sismos >= 1),
    CONSTRAINT ck_fact_actividad_celda_mes_mag   CHECK (mag_max BETWEEN -3 AND 10
                                                        AND mag_media BETWEEN -3 AND 10),
    CONSTRAINT fk_fact_actividad_celda_mes_celda FOREIGN KEY (id_celda)
        REFERENCES dim_celda (id_celda)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

--  4. fact_anomalia (Regla 5: tabla puente M:N entre celda-mes y modelo)
--  Almacena la salida de Isolation Forest: score (decision_function de
--  scikit-learn), etiqueta booleana es_anomalia, marca de tiempo UTC y FK
--  compuesta hacia el hecho evaluado (fact_actividad_celda_mes).
CREATE TABLE IF NOT EXISTS fact_anomalia (
    id_celda         INTEGER       CONSTRAINT nn_fact_anomalia_id_celda        NOT NULL,
    anio             INTEGER       CONSTRAINT nn_fact_anomalia_anio            NOT NULL,
    mes              INTEGER       CONSTRAINT nn_fact_anomalia_mes             NOT NULL,
    id_modelo        INTEGER       CONSTRAINT nn_fact_anomalia_id_modelo       NOT NULL,
    score            NUMERIC(7,6)  CONSTRAINT nn_fact_anomalia_score           NOT NULL,
    es_anomalia      BOOLEAN       CONSTRAINT nn_fact_anomalia_es_anomalia     NOT NULL,
    fecha_deteccion  TIMESTAMPTZ   CONSTRAINT nn_fact_anomalia_fecha_deteccion NOT NULL
                                   DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_fact_anomalia PRIMARY KEY (id_celda, anio, mes, id_modelo),
    CONSTRAINT ck_fact_anomalia_score CHECK (score BETWEEN -1 AND 1),
    CONSTRAINT fk_fact_anomalia_actividad FOREIGN KEY (id_celda, anio, mes)
        REFERENCES fact_actividad_celda_mes (id_celda, anio, mes)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_fact_anomalia_modelo FOREIGN KEY (id_modelo)
        REFERENCES dim_modelo_ml (id_modelo)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

--  Creo índices de apoyo únicamente sobre las tablas nuevas para acelerar
--  las consultas por modelo y el filtrado de celdas anómalas.
CREATE INDEX IF NOT EXISTS idx_fact_anomalia_modelo
    ON fact_anomalia (id_modelo);
CREATE INDEX IF NOT EXISTS idx_fact_anomalia_anomalas
    ON fact_anomalia (id_modelo, anio, mes) WHERE es_anomalia;

/*  ______________________________________________________________________________
    |                                                                            |
    |    MÓDULO 2: Vista auxiliar para mapear sismos reales a celdas 1° x 1°     |
    |____________________________________________________________________________|
*/

--  5. vw_sismo_celda_mes
--  Como fact_impacto_sismos_imputed no tiene PK, uso DISTINCT ON (id_sismo)
--  para evitar contar dos veces un sismo repetido. Asigno cada evento a su
--  celda usando floor(latitud) y floor(longitud) y filtro valores fuera de
--  dominio para que la carga nunca viole los CHECK de las tablas nuevas.
CREATE OR REPLACE VIEW vw_sismo_celda_mes AS
WITH hecho AS (
    SELECT DISTINCT ON (f.id_sismo)
           f.id_sismo, f.id_zonas, f.id_tiempo, f.poblacion_afectada, f.impacto_economico
    FROM fact_impacto_sismos_imputed f
    ORDER BY f.id_sismo, f.id_tiempo, f.id_zonas
)
SELECT s.id_sismo,
       t.fecha, t.hora_utc, t.anio, t.mes,
       s.magnitud, s.profundidad, s.latitud, s.longitud,
       floor(s.latitud)::NUMERIC(6,3)  AS lat_min,
       floor(s.longitud)::NUMERIC(7,3) AS lon_min,
       h.id_zonas, h.poblacion_afectada, h.impacto_economico
FROM hecho h
JOIN dim_sismos s ON s.id_sismo   = h.id_sismo
JOIN dim_tiempo t ON t.id_tiempo  = h.id_tiempo
WHERE s.latitud   >= -90  AND s.latitud   < 90
  AND s.longitud  >= -180 AND s.longitud  < 180
  AND s.magnitud  BETWEEN -3 AND 10
  AND t.anio      BETWEEN 1900 AND 2100
  AND t.mes       BETWEEN 1 AND 12;

COMMIT;

/*  ______________________________________________________________________________
    |                                                                            |
    |     MÓDULO 3: Demostración y consulta imposible antes del cambio (8.3)     |
    |____________________________________________________________________________|
*/

BEGIN;

--  2.0 Semilla sintética de respaldo: solo inserta 9 sismos de ejemplo si la
--  base está vacía. Con los 319,592 registros reales de DWSismos no hace nada.
DO $seed$
BEGIN
    IF EXISTS (SELECT 1 FROM fact_impacto_sismos_imputed) THEN
        RAISE NOTICE 'DWSismos tiene datos reales: no se insertan datos sintéticos.';
        RETURN;
    END IF;
    RAISE NOTICE 'Hechos vacíos: se insertan datos SINTÉTICOS (ids 900001 en adelante).';

    INSERT INTO dim_economia (id_economia, nombre_entidad, entidad)
    VALUES (900001, 'ENTIDAD DEMO', 9001);

    INSERT INTO dim_zonas (id_zonas, entidad, nom_ent, pobtot, pobfem, pobmas) VALUES
        (900001, 9001, 'ENTIDAD DEMO A', 1500000,  770000,  730000),
        (900002, 9002, 'ENTIDAD DEMO B', 9200000, 4800000, 4400000);

    INSERT INTO dim_tiempo (id_tiempo, hora_utc, fecha, anio, mes, dia, trimestre) VALUES
        (900001, '04:49:21', DATE '2017-09-07', 2017,  9,  7, 3),
        (900002, '18:14:40', DATE '2017-09-19', 2017,  9, 19, 3),
        (900003, '12:00:05', DATE '2017-10-10', 2017, 10, 10, 4),
        (900004, '03:30:12', DATE '2018-01-15', 2018,  1, 15, 1);

    INSERT INTO dim_sismos (id_sismo, magnitud, latitud, longitud, profundidad,
                            referencia_de_localizacion, estado, nombre_estado) VALUES
        --  Celda A: lat 16-17, lon -95 a -94
        (900001, 8.2, 16.2, -94.1, 50.0, 'DEMO A1', NULL, NULL),
        (900002, 5.9, 16.5, -94.4, 35.0, 'DEMO A2', NULL, NULL),
        (900003, 6.1, 16.8, -94.9, 28.0, 'DEMO A3', 'XX', 'ENTIDAD DEMO A'),
        (900004, 4.8, 16.3, -94.6, 20.0, 'DEMO A4', 'XX', 'ENTIDAD DEMO A'),
        (900005, 5.2, 16.9, -94.2, 33.0, 'DEMO A5', NULL, NULL),
        (900006, 5.0, 16.4, -94.3, 40.0, 'DEMO A6', 'XX', 'ENTIDAD DEMO A'),
        --  Celda B: lat 19-20, lon -100 a -99
        (900007, 3.9, 19.4, -99.1, 12.0, 'DEMO B1', 'YY', 'ENTIDAD DEMO B'),
        (900008, 4.1, 19.6, -99.5, 15.0, 'DEMO B2', NULL, NULL),
        (900009, 3.8, 19.2, -99.8, 10.0, 'DEMO B3', 'YY', 'ENTIDAD DEMO B');

    INSERT INTO fact_impacto_sismos_imputed
        (id_sismo, id_zonas, id_economia, id_tiempo, poblacion_afectada, impacto_economico,
         determinante_de_riesgo, riesgo_proporcional, indice_zscore) VALUES
        (900001, 900001, 900001, 900001, 250000, 1500000000, 0.80, 0.25, 2.10),
        (900002, 900001, 900001, 900001,  60000,  120000000, 0.40, 0.10, 0.90),
        (900003, 900001, 900001, 900002,  90000,  210000000, 0.45, 0.12, 1.10),
        (900004, 900001, 900001, 900002,  15000,   18000000, 0.20, 0.03, 0.10),
        (900005, 900001, 900001, 900002,  30000,   45000000, 0.30, 0.06, 0.40),
        (900006, 900001, 900001, 900003,  25000,   40000000, 0.28, 0.05, 0.30),
        (900007, 900002, 900001, 900001,   8000,    9000000, 0.10, 0.01, -0.20),
        (900008, 900002, 900001, 900003,  10000,   11000000, 0.11, 0.01, -0.10),
        (900009, 900002, 900001, 900004,   7000,    8000000, 0.09, 0.01, -0.30);
END
$seed$;

--  2.1 Diagnóstico inicial: verifico cuántas filas tiene la tabla de hechos,
--  cuántos sismos distintos existen y cuántos pasan los filtros de dominio.
SELECT (SELECT count(*) FROM fact_impacto_sismos_imputed)                 AS filas_hecho,
       (SELECT count(DISTINCT id_sismo) FROM fact_impacto_sismos_imputed) AS sismos_distintos,
       (SELECT count(*) FROM vw_sismo_celda_mes)                          AS sismos_utilizables;

--  2.2 Lleno dim_celda con todas las celdas 1° x 1° que tuvieron actividad.
INSERT INTO dim_celda (lat_min, lat_max, lon_min, lon_max)
SELECT DISTINCT v.lat_min, v.lat_min + 1, v.lon_min, v.lon_min + 1
FROM vw_sismo_celda_mes v
ON CONFLICT ON CONSTRAINT uq_dim_celda_limites DO NOTHING;

--  2.3 Agrego la actividad sísmica por celda y mes en fact_actividad_celda_mes.
--  Para energia_log uso la relación de Gutenberg-Richter: log10(E) = 1.5*M + 4.8.
INSERT INTO fact_actividad_celda_mes
       (id_celda, anio, mes, n_sismos, mag_max, mag_media, prof_media, energia_log)
SELECT c.id_celda, v.anio, v.mes,
       count(*)::INTEGER,
       round(max(v.magnitud)::NUMERIC, 2),
       round(avg(v.magnitud)::NUMERIC, 4),
       round(avg(v.profundidad)::NUMERIC, 3),
       round(log10(sum(power(10::DOUBLE PRECISION, 1.5 * v.magnitud + 4.8)))::NUMERIC, 4)
FROM vw_sismo_celda_mes v
JOIN dim_celda c ON c.lat_min = v.lat_min AND c.lon_min = v.lon_min
GROUP BY c.id_celda, v.anio, v.mes
ON CONFLICT ON CONSTRAINT pk_fact_actividad_celda_mes DO UPDATE
    SET n_sismos    = EXCLUDED.n_sismos,
        mag_max     = EXCLUDED.mag_max,
        mag_media   = EXCLUDED.mag_media,
        prof_media  = EXCLUDED.prof_media,
        energia_log = EXCLUDED.energia_log;

--  2.4 Registro la versión de demostración del modelo Isolation Forest.
INSERT INTO dim_modelo_ml (nombre, version, parametros)
VALUES ('IsolationForest', '0.1-demo',
        '{"n_estimators": 200, "max_samples": "auto", "contamination": 0.05, "random_state": 42,
          "nota": "detecciones de prueba generadas en SQL; no provienen del modelo entrenado"}'::jsonb)
ON CONFLICT ON CONSTRAINT uq_dim_modelo_ml_nombre_version DO NOTHING;

--  2.5 Inserto detecciones de prueba marcando como anómalo (score < 0) el
--  5 % superior de celdas-mes con mayor energía sísmica acumulada.
INSERT INTO fact_anomalia (id_celda, anio, mes, id_modelo, score, es_anomalia)
SELECT r.id_celda, r.anio, r.mes, m.id_modelo, r.score, r.score < 0
FROM (
    SELECT a.id_celda, a.anio, a.mes,
           round(((0.95 - percent_rank() OVER (
                      ORDER BY a.energia_log, a.n_sismos, a.id_celda, a.anio, a.mes)) * 0.5)::NUMERIC, 6) AS score
    FROM fact_actividad_celda_mes a
) r
CROSS JOIN (SELECT id_modelo FROM dim_modelo_ml
            WHERE nombre = 'IsolationForest' AND version = '0.1-demo') m
ON CONFLICT ON CONSTRAINT pk_fact_anomalia DO UPDATE
    SET score = EXCLUDED.score,
        es_anomalia = EXCLUDED.es_anomalia,
        fecha_deteccion = CURRENT_TIMESTAMP;

/*  ______________________________________________________________________________
    |                                                                            |
    |     MÓDULO 4: Consultas de demostración (resumen, detalle y cobertura)     |
    |____________________________________________________________________________|
*/

--  2.6 CONSULTA A — Resumen por celda-mes anómala.
--  Cruza las anomalías detectadas con su modelo, su celda, sus sismos reales
--  y los datos socioeconómicos de dim_zonas (imposible antes del cambio).
SELECT c.id_celda,
       c.lat_min, c.lat_max, c.lon_min, c.lon_max,
       an.anio, an.mes,
       an.score, an.fecha_deteccion,
       m.nombre  AS modelo,
       m.version AS version_modelo,
       a.n_sismos          AS n_sismos_registrados,
       count(s.id_sismo)   AS sismos_reales_cruzados,
       max(s.magnitud)     AS mag_max_real,
       string_agg(DISTINCT z.nom_ent, ', ' ORDER BY z.nom_ent) AS entidades,
       sum(s.poblacion_afectada) AS poblacion_afectada_total,
       sum(s.impacto_economico)  AS impacto_economico_total
FROM fact_anomalia an
JOIN dim_modelo_ml m              ON m.id_modelo = an.id_modelo
JOIN dim_celda c                  ON c.id_celda  = an.id_celda
JOIN fact_actividad_celda_mes a   ON a.id_celda  = an.id_celda
                                 AND a.anio      = an.anio
                                 AND a.mes       = an.mes
JOIN vw_sismo_celda_mes s         ON s.lat_min   = c.lat_min
                                 AND s.lon_min   = c.lon_min
                                 AND s.anio      = an.anio
                                 AND s.mes       = an.mes
LEFT JOIN dim_zonas z             ON z.id_zonas  = s.id_zonas
WHERE an.es_anomalia
  AND m.nombre = 'IsolationForest' AND m.version = '0.1-demo'
GROUP BY c.id_celda, c.lat_min, c.lat_max, c.lon_min, c.lon_max,
         an.anio, an.mes, an.score, an.fecha_deteccion, m.nombre, m.version, a.n_sismos
ORDER BY an.score ASC, an.anio, an.mes
LIMIT 10;

--  2.7 CONSULTA B — Detalle de los sismos reales de las 3 celdas más anómalas.
WITH top_anomalias AS (
    SELECT an.id_celda, an.anio, an.mes, an.score, c.lat_min, c.lon_min
    FROM fact_anomalia an
    JOIN dim_modelo_ml m ON m.id_modelo = an.id_modelo
    JOIN dim_celda c     ON c.id_celda  = an.id_celda
    WHERE an.es_anomalia AND m.nombre = 'IsolationForest' AND m.version = '0.1-demo'
    ORDER BY an.score ASC, an.anio, an.mes
    LIMIT 3
)
SELECT x.id_celda, x.lat_min, x.lon_min, x.anio, x.mes, x.score,
       s.id_sismo, s.fecha, s.hora_utc, s.magnitud, s.profundidad, s.latitud, s.longitud,
       z.nom_ent AS entidad, z.pobtot AS poblacion_entidad,
       s.poblacion_afectada, s.impacto_economico
FROM top_anomalias x
JOIN vw_sismo_celda_mes s ON s.lat_min = x.lat_min AND s.lon_min = x.lon_min
                         AND s.anio = x.anio AND s.mes = x.mes
LEFT JOIN dim_zonas z     ON z.id_zonas = s.id_zonas
ORDER BY x.score, s.fecha, s.hora_utc;

--  2.8 CONSULTA C — Cobertura de entidad: verifica cuántos sismos tienen vacío
--  dim_sismos.estado pero sí recuperan su entidad federativa desde dim_zonas.
SELECT count(*) AS sismos_utilizables,
       count(*) FILTER (WHERE s.estado IS NULL OR btrim(s.estado) = '') AS con_estado_vacio,
       count(*) FILTER (WHERE (s.estado IS NULL OR btrim(s.estado) = '')
                          AND z.nom_ent IS NOT NULL)                    AS con_entidad_en_dim_zonas
FROM vw_sismo_celda_mes v
JOIN dim_sismos s     ON s.id_sismo = v.id_sismo
LEFT JOIN dim_zonas z ON z.id_zonas = v.id_zonas;

COMMIT;   --  Confirma la transacción (o usar ROLLBACK para revertir la demostración)

--  LIMPIEZA OPCIONAL (para dejar vacías las tablas antes de correr ml-worker)
--  DELETE FROM fact_anomalia WHERE id_modelo IN
--      (SELECT id_modelo FROM dim_modelo_ml WHERE nombre = 'IsolationForest' AND version = '0.1-demo');
--  DELETE FROM dim_modelo_ml WHERE nombre = 'IsolationForest' AND version = '0.1-demo';

/*  ______________________________________________________________________________
    |                                                                            |
    |  "Los datos son una cosa preciosa y durarán más que los propios            |
    |   sistemas."                                                               |
    |                                                       ~Tim Berners-Lee~    |
    |____________________________________________________________________________|
*/