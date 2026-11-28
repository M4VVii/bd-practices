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
    |           Pruebas de integridad y restricciones (Ejercicio 6.2).           |
    |                                                                            |
    |   ALUMNO:                                                                  |
    |    - Valencia Villanueva Adrian                                            |
    |      GitHub: M4VVii                                                        |
    |____________________________________________________________________________|
    |                                                                            |
    |   OBJETIVO: Comprobar en vivo que PostgreSQL acepta un juego de datos      |
    |   semilla válidos (Parte A), rechaza 11 intentos de violar PK, FK, UNIQUE, |
    |   CHECK, NOT NULL, disyunción y ON DELETE RESTRICT (Parte B), y propaga el |
    |   borrado en cascada en las entidades débiles (Parte C).                   |
    |                                                                            |
    |   IMPORTANTE: Ejecutar SIN ON_ERROR_STOP para que psql avance tras cada    |
    |   error esperado en la Parte B: psql -U <usuario> -d <base> -f <archivo>   |
    |____________________________________________________________________________|
*/

--  Vacío todas las tablas y reinicio los contadores IDENTITY para que
--  los identificadores vuelvan a arrancar desde 1 y sean predecibles.
TRUNCATE TABLE despliegue, entrenada_con, version_modelo, modelo_ml,
               dataset, docente, estudiante, usuario, equipo
    RESTART IDENTITY;

/*  ______________________________________________________________________________
    |                                                                            |
    |    PARTE A: Inserción de datos semilla válidos (deben pasar sin error)     |
    |____________________________________________________________________________|
*/

BEGIN;

INSERT INTO equipo (nombre_equipo) VALUES
    ('Equipo Alfa'),     --  id_equipo = 1
    ('Equipo Beta');     --  id_equipo = 2

--  Inserto un estudiante, un docente y una usuaria GENERAL para demostrar
--  que la jerarquía admite usuarios sin especialización (parcial).
INSERT INTO usuario (nombre, id_equipo, tipo_usuario) VALUES
    ('Ana López',   1, 'ESTUDIANTE'),   --  id_usuario = 1
    ('Carlos Ruiz', 1, 'DOCENTE'),      --  id_usuario = 2
    ('Marta Díaz',  2, 'GENERAL');      --  id_usuario = 3

INSERT INTO estudiante (id_usuario, boleta, semestre) VALUES
    (1, '2023630001', 5);

INSERT INTO docente (id_usuario, academia, num_empleado) VALUES
    (2, 'Ciencia de Datos', '0012345');

INSERT INTO dataset (fecha_carga, formato, id_usuario) VALUES
    (DATE '2026-11-01', 'CSV',     1),  --  id_dataset = 1 (preparado por Ana)
    (DATE '2026-11-03', 'PARQUET', 2);  --  id_dataset = 2 (preparado por Carlos)

INSERT INTO modelo_ml (nombre_modelo, tipo_algoritmo, id_equipo) VALUES
    ('Clasificador de churn',  'Random Forest',    1),  --  id_modelo = 1
    ('Detector de anomalías',  'Isolation Forest', 2);  --  id_modelo = 2

INSERT INTO version_modelo (id_modelo, no_version, fecha_creacion, precision_obtenida) VALUES
    (1, 1, TIMESTAMPTZ '2026-11-02 10:00:00-06', 0.9100),
    (1, 2, TIMESTAMPTZ '2026-11-05 12:30:00-06', 0.9350),
    (2, 1, TIMESTAMPTZ '2026-11-06 09:15:00-06', 0.8800);

--  Pruebo la cardinalidad M:N entrenando una versión con varios datasets y
--  reutilizando un mismo dataset en distintas versiones.
INSERT INTO entrenada_con (id_modelo, no_version, id_dataset) VALUES
    (1, 1, 1),
    (1, 2, 1),
    (1, 2, 2),
    (2, 1, 2);

INSERT INTO despliegue (id_modelo, no_version, id_despliegue, entorno) VALUES
    (1, 2, 1, 'PRUEBAS'),
    (1, 2, 2, 'PRODUCCION'),
    (2, 1, 1, 'DESARROLLO');

COMMIT;

--  Confirmo los conteos de la semilla (esperado: 2, 3, 1, 1, 2, 2, 3, 4, 3)
SELECT 'equipo' AS tabla, count(*) AS filas FROM equipo
UNION ALL SELECT 'usuario',        count(*) FROM usuario
UNION ALL SELECT 'estudiante',     count(*) FROM estudiante
UNION ALL SELECT 'docente',        count(*) FROM docente
UNION ALL SELECT 'dataset',        count(*) FROM dataset
UNION ALL SELECT 'modelo_ml',      count(*) FROM modelo_ml
UNION ALL SELECT 'version_modelo', count(*) FROM version_modelo
UNION ALL SELECT 'entrenada_con',  count(*) FROM entrenada_con
UNION ALL SELECT 'despliegue',     count(*) FROM despliegue;

/*  ______________________________________________________________________________
    |                                                                            |
    |       PARTE B: Sentencias diseñadas para ser rechazadas por el SGBD        |
    |____________________________________________________________________________|
*/

--  B1. VIOLACIÓN DE FOREIGN KEY (fk_dataset_usuario)
--  Intento registrar un dataset asignado al usuario 999 que no existe.
INSERT INTO dataset (fecha_carga, formato, id_usuario)
VALUES (DATE '2026-11-10', 'CSV', 999);

--  B2. VIOLACIÓN DE CHECK (ck_version_modelo_precision)
--  La precisión es una fracción entre 0 y 1; mando 1.5 para que falle.
INSERT INTO version_modelo (id_modelo, no_version, fecha_creacion, precision_obtenida)
VALUES (1, 3, TIMESTAMPTZ '2026-11-10 09:00:00-06', 1.5000);

--  B3. VIOLACIÓN DE UNIQUE (uq_equipo_nombre)
--  Intento duplicar el nombre 'Equipo Alfa' que ya existe.
INSERT INTO equipo (nombre_equipo) VALUES ('Equipo Alfa');

--  B4. VIOLACIÓN DE NOT NULL (modelo_ml.id_equipo)
--  Todo modelo debe pertenecer a un equipo; pasar NULL debe rechazarse.
INSERT INTO modelo_ml (nombre_modelo, tipo_algoritmo, id_equipo)
VALUES ('Modelo huérfano', 'XGBoost', NULL);

--  B5. VIOLACIÓN DE PRIMARY KEY COMPUESTA (pk_version_modelo)
--  La versión 1 del modelo 1 ya existe: no se puede repetir el discriminador.
INSERT INTO version_modelo (id_modelo, no_version, fecha_creacion, precision_obtenida)
VALUES (1, 1, TIMESTAMPTZ '2026-11-10 09:00:00-06', 0.9000);

--  B6. VIOLACIÓN DE FK COMPUESTA EN ENTIDAD DÉBIL (fk_despliegue_version)
--  No se puede desplegar la versión 99 del modelo 1 porque no existe.
INSERT INTO despliegue (id_modelo, no_version, id_despliegue, entorno)
VALUES (1, 99, 1, 'PRUEBAS');

--  B7. VIOLACIÓN DE CHECK DE DOMINIO (ck_despliegue_entorno)
--  'PRODUCCION_X' no forma parte de los cuatro entornos permitidos.
INSERT INTO despliegue (id_modelo, no_version, id_despliegue, entorno)
VALUES (2, 1, 2, 'PRODUCCION_X');

--  B8. DISYUNCIÓN DE LA JERARQUÍA (fk_docente_usuario)
--  Ana López (usuario 1) ya es ESTUDIANTE; la FK compuesta (id_usuario,
--  tipo_usuario) bloquea que también la dé de alta como DOCENTE.
INSERT INTO docente (id_usuario, academia, num_empleado)
VALUES (1, 'Sistemas Digitales', '0099999');

--  B9 y B10. Validación de restricciones propias del subtipo ESTUDIANTE
--  Primero creo un usuario válido (recibirá id_usuario = 4) y luego
--  pruebo una boleta duplicada y una boleta con formato inválido.
INSERT INTO usuario (nombre, id_equipo, tipo_usuario)
VALUES ('Luis Pérez', 2, 'ESTUDIANTE');

--  B9. VIOLACIÓN DE UNIQUE (uq_estudiante_boleta): boleta ya usada por Ana.
INSERT INTO estudiante (id_usuario, boleta, semestre)
VALUES (4, '2023630001', 3);

--  B10. VIOLACIÓN DE CHECK (ck_estudiante_boleta): debe tener 8 a 10 dígitos.
INSERT INTO estudiante (id_usuario, boleta, semestre)
VALUES (4, 'ABC123', 3);

--  Inserción válida del perfil de Luis Pérez (debe pasar sin error):
INSERT INTO estudiante (id_usuario, boleta, semestre)
VALUES (4, '2023630002', 3);

--  B11. PROTECCIÓN REFERENCIAL ON DELETE RESTRICT (fk_dataset_usuario)
--  Intento borrar a Ana López (usuario 1), quien preparó el dataset 1.
DELETE FROM usuario WHERE id_usuario = 1;

/*  ______________________________________________________________________________
    |                                                                            |
    |    PARTE C: Prueba de ON DELETE CASCADE en entidades débiles (Regla 8)     |
    |____________________________________________________________________________|
*/

--  Borro el modelo 1 dentro de una transacción con ROLLBACK al final:
--  deben desaparecer en cascada sus 2 versiones, sus 3 entrenamientos y sus
--  2 despliegues, dejando únicamente los registros del modelo 2 (1, 1, 1).
BEGIN;
DELETE FROM modelo_ml WHERE id_modelo = 1;

SELECT 'version_modelo' AS tabla, count(*) AS filas_restantes FROM version_modelo
UNION ALL SELECT 'entrenada_con', count(*) FROM entrenada_con
UNION ALL SELECT 'despliegue',    count(*) FROM despliegue;

ROLLBACK;

/*  ______________________________________________________________________________
    |                                                                            |
    |  "La calidad nunca es un accidente, siempre es el resultado de un          |
    |   esfuerzo de la inteligencia."                                            |
    |                                                           ~John Ruskin~    |
    |____________________________________________________________________________|
*/