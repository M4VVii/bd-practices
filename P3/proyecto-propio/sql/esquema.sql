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
    |           Proyecto propio: Trazabilidad MLOps (Ejercicios 6.1 y 6.2).      |
    |                                                                            |
    |   ALUMNO:                                                                  |
    |    - Valencia Villanueva Adrian                                            |
    |      GitHub: M4VVii                                                        |
    |____________________________________________________________________________|
    |                                                                            |
    |   OBJETIVO: Traducir el modelo EER de Trazabilidad MLOps a tablas en       |
    |   PostgreSQL 13+ respetando el orden topológico de dependencias (padres    |
    |   antes que hijos) y nombrando explícitamente cada restricción (PK, FK,    |
    |   UNIQUE y CHECK) para proteger la integridad del dominio desde el SGBD.   |
    |                                                                            |
    |   USO: psql -U <usuario> -d <base> -f sql/esquema.sql                      |
    |____________________________________________________________________________|
*/

/*  ______________________________________________________________________________
    |                                                                            |
    |        MÓDULO 1: Reinicio idempotente y entidades fuertes (Regla 1)        |
    |____________________________________________________________________________|
*/

BEGIN;

--  Borro las tablas en orden inverso a sus dependencias para poder volver
--  a correr el script completo desde cero sin errores de llaves foráneas.
DROP TABLE IF EXISTS despliegue, entrenada_con, version_modelo, modelo_ml,
                     dataset, docente, estudiante, usuario, equipo;

--  1. EQUIPO (Regla 1: entidad fuerte)
--  Guardo aquí los equipos de trabajo. Uso IDENTITY para que PostgreSQL
--  genere el ID solo, y declaro UNIQUE el nombre para evitar dos equipos
--  iguales que confundan a los integrantes.
CREATE TABLE equipo (
    id_equipo      INTEGER      GENERATED ALWAYS AS IDENTITY,
    nombre_equipo  VARCHAR(100) NOT NULL,
    CONSTRAINT pk_equipo        PRIMARY KEY (id_equipo),
    CONSTRAINT uq_equipo_nombre UNIQUE (nombre_equipo),
    CONSTRAINT ck_equipo_nombre CHECK (length(btrim(nombre_equipo)) > 0)
);

--  2. USUARIO (Regla 1: supertipo; Regla 4: FK de INTEGRA; Regla 9-A)
--  Representa a cualquier persona registrada en la plataforma:
--    - 'GENERAL'    -> usuario sin especialización (jerarquía parcial)
--    - 'ESTUDIANTE' -> debe tener su fila complementaria en estudiante
--    - 'DOCENTE'    -> debe tener su fila complementaria en docente
--  La restricción UNIQUE (id_usuario, tipo_usuario) sirve como destino de las
--  FK compuestas de los subtipos y garantiza la disyunción (d) en el DDL.
--  Uso ON DELETE RESTRICT en id_equipo para impedir que se borre un equipo
--  que aún tiene integrantes activos.
CREATE TABLE usuario (
    id_usuario    INTEGER      GENERATED ALWAYS AS IDENTITY,
    nombre        VARCHAR(150) NOT NULL,
    id_equipo     INTEGER      NOT NULL,
    tipo_usuario  VARCHAR(10)  NOT NULL DEFAULT 'GENERAL',
    CONSTRAINT pk_usuario         PRIMARY KEY (id_usuario),
    CONSTRAINT uq_usuario_id_tipo UNIQUE (id_usuario, tipo_usuario),
    CONSTRAINT ck_usuario_nombre  CHECK (length(btrim(nombre)) > 0),
    CONSTRAINT ck_usuario_tipo    CHECK (tipo_usuario IN ('GENERAL', 'ESTUDIANTE', 'DOCENTE')),
    CONSTRAINT fk_usuario_equipo  FOREIGN KEY (id_equipo)
        REFERENCES equipo (id_equipo)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
CREATE INDEX idx_usuario_id_equipo ON usuario (id_equipo);

/*  ______________________________________________________________________________
    |                                                                            |
    |       MÓDULO 2: Jerarquía de especialización de USUARIO (Regla 9-A)        |
    |____________________________________________________________________________|
*/

--  3. ESTUDIANTE (Regla 9, estrategia A: tabla de subtipo)
--  Comparte id_usuario como PK y FK hacia usuario. Con ON DELETE CASCADE, si
--  elimino al usuario se borra su perfil de estudiante; con ON UPDATE
--  RESTRICT evito que cambie su tipo sin limpiar antes este registro.
CREATE TABLE estudiante (
    id_usuario    INTEGER      NOT NULL,
    tipo_usuario  VARCHAR(10)  NOT NULL DEFAULT 'ESTUDIANTE',
    boleta        VARCHAR(10)  NOT NULL,
    semestre      SMALLINT     NOT NULL,
    CONSTRAINT pk_estudiante          PRIMARY KEY (id_usuario),
    CONSTRAINT uq_estudiante_boleta   UNIQUE (boleta),
    CONSTRAINT ck_estudiante_tipo     CHECK (tipo_usuario = 'ESTUDIANTE'),
    CONSTRAINT ck_estudiante_boleta   CHECK (boleta ~ '^[0-9]{8,10}$'),
    CONSTRAINT ck_estudiante_semestre CHECK (semestre BETWEEN 1 AND 12),
    CONSTRAINT fk_estudiante_usuario  FOREIGN KEY (id_usuario, tipo_usuario)
        REFERENCES usuario (id_usuario, tipo_usuario)
        ON DELETE CASCADE
        ON UPDATE RESTRICT
);

--  4. DOCENTE (Regla 9, estrategia A: tabla de subtipo)
--  Misma mecánica que estudiante: el CHECK fija tipo_usuario = 'DOCENTE' y
--  la FK compuesta impide que un mismo usuario esté en ambas tablas a la vez.
CREATE TABLE docente (
    id_usuario    INTEGER      NOT NULL,
    tipo_usuario  VARCHAR(10)  NOT NULL DEFAULT 'DOCENTE',
    academia      VARCHAR(100) NOT NULL,
    num_empleado  VARCHAR(20)  NOT NULL,
    CONSTRAINT pk_docente              PRIMARY KEY (id_usuario),
    CONSTRAINT uq_docente_num_empleado UNIQUE (num_empleado),
    CONSTRAINT ck_docente_tipo         CHECK (tipo_usuario = 'DOCENTE'),
    CONSTRAINT ck_docente_academia     CHECK (length(btrim(academia)) > 0),
    CONSTRAINT ck_docente_num_empleado CHECK (length(btrim(num_empleado)) > 0),
    CONSTRAINT fk_docente_usuario      FOREIGN KEY (id_usuario, tipo_usuario)
        REFERENCES usuario (id_usuario, tipo_usuario)
        ON DELETE CASCADE
        ON UPDATE RESTRICT
);

/*  ______________________________________________________________________________
    |                                                                            |
    |        MÓDULO 3: Activos principales de MLOps: DATASET y MODELO_ML         |
    |____________________________________________________________________________|
*/

--  5. DATASET (Regla 1: entidad fuerte; Regla 4: FK de PREPARA)
--  Cada dataset lo prepara exactamente un usuario (NOT NULL). Aplico
--  ON DELETE RESTRICT para no perder la autoría de quién preparó los datos.
CREATE TABLE dataset (
    id_dataset   INTEGER     GENERATED ALWAYS AS IDENTITY,
    fecha_carga  DATE        NOT NULL DEFAULT CURRENT_DATE,
    formato      VARCHAR(20) NOT NULL,
    id_usuario   INTEGER     NOT NULL,
    CONSTRAINT pk_dataset         PRIMARY KEY (id_dataset),
    CONSTRAINT ck_dataset_fecha   CHECK (fecha_carga >= DATE '2000-01-01'),
    CONSTRAINT ck_dataset_formato CHECK (formato IN ('CSV', 'TSV', 'JSON', 'PARQUET',
                                                     'AVRO', 'ORC', 'XLSX', 'TXT')),
    CONSTRAINT fk_dataset_usuario FOREIGN KEY (id_usuario)
        REFERENCES usuario (id_usuario)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
CREATE INDEX idx_dataset_id_usuario ON dataset (id_usuario);

--  6. MODELO_ML (Regla 1: entidad fuerte; Regla 4: FK de POSEE)
--  Un modelo pertenece siempre a un equipo (NOT NULL) y su nombre no puede
--  repetirse dentro del mismo equipo (UNIQUE compuesto).
CREATE TABLE modelo_ml (
    id_modelo       INTEGER      GENERATED ALWAYS AS IDENTITY,
    nombre_modelo   VARCHAR(100) NOT NULL,
    tipo_algoritmo  VARCHAR(60)  NOT NULL,
    id_equipo       INTEGER      NOT NULL,
    CONSTRAINT pk_modelo_ml                PRIMARY KEY (id_modelo),
    CONSTRAINT uq_modelo_ml_equipo_nombre  UNIQUE (id_equipo, nombre_modelo),
    CONSTRAINT ck_modelo_ml_nombre         CHECK (length(btrim(nombre_modelo)) > 0),
    CONSTRAINT ck_modelo_ml_algoritmo      CHECK (length(btrim(tipo_algoritmo)) > 0),
    CONSTRAINT fk_modelo_ml_equipo         FOREIGN KEY (id_equipo)
        REFERENCES equipo (id_equipo)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);

/*  ______________________________________________________________________________
    |                                                                            |
    |         MÓDULO 4: Entidades débiles y relación M:N (Reglas 5 y 8)          |
    |____________________________________________________________________________|
*/

--  7. VERSION_MODELO (Regla 8: entidad débil por identificación; relación TIENE)
--  Su discriminador parcial es no_version, así que su PK junta id_modelo +
--  no_version. Uso ON DELETE CASCADE porque una versión no existe sin su
--  modelo propietario.
CREATE TABLE version_modelo (
    id_modelo          INTEGER       NOT NULL,
    no_version         INTEGER       NOT NULL,
    fecha_creacion     TIMESTAMPTZ   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    precision_obtenida NUMERIC(5,4)  NOT NULL,
    CONSTRAINT pk_version_modelo           PRIMARY KEY (id_modelo, no_version),
    CONSTRAINT ck_version_modelo_no        CHECK (no_version > 0),
    CONSTRAINT ck_version_modelo_precision CHECK (precision_obtenida BETWEEN 0 AND 1),
    CONSTRAINT fk_version_modelo_modelo    FOREIGN KEY (id_modelo)
        REFERENCES modelo_ml (id_modelo)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

--  8. ENTRENADA_CON (Regla 5: tabla puente de la relación M:N)
--  Conecta versiones con datasets sin permitir pares repetidos. Defino
--  CASCADE hacia version_modelo y RESTRICT hacia dataset para proteger la
--  trazabilidad de los datos con los que se entrenó cada modelo.
CREATE TABLE entrenada_con (
    id_modelo   INTEGER NOT NULL,
    no_version  INTEGER NOT NULL,
    id_dataset  INTEGER NOT NULL,
    CONSTRAINT pk_entrenada_con         PRIMARY KEY (id_modelo, no_version, id_dataset),
    CONSTRAINT fk_entrenada_con_version FOREIGN KEY (id_modelo, no_version)
        REFERENCES version_modelo (id_modelo, no_version)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_entrenada_con_dataset FOREIGN KEY (id_dataset)
        REFERENCES dataset (id_dataset)
        ON DELETE RESTRICT
        ON UPDATE CASCADE
);
CREATE INDEX idx_entrenada_con_id_dataset ON entrenada_con (id_dataset);

--  9. DESPLIEGUE (Regla 8: entidad débil transitiva; relación SE_DESPLIEGA_EN)
--  Como depende de version_modelo (que a su vez depende de modelo_ml), su PK
--  arrastra las tres columnas: (id_modelo, no_version, id_despliegue).
CREATE TABLE despliegue (
    id_modelo      INTEGER     NOT NULL,
    no_version     INTEGER     NOT NULL,
    id_despliegue  INTEGER     NOT NULL,
    entorno        VARCHAR(20) NOT NULL,
    CONSTRAINT pk_despliegue         PRIMARY KEY (id_modelo, no_version, id_despliegue),
    CONSTRAINT ck_despliegue_id      CHECK (id_despliegue > 0),
    CONSTRAINT ck_despliegue_entorno CHECK (entorno IN ('DESARROLLO', 'PRUEBAS',
                                                        'STAGING', 'PRODUCCION')),
    CONSTRAINT fk_despliegue_version FOREIGN KEY (id_modelo, no_version)
        REFERENCES version_modelo (id_modelo, no_version)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

COMMIT;

/*  ______________________________________________________________________________
    |                                                                            |
    |  "Sin datos, solo eres otra persona más con una opinión."                  |
    |                                                     ~W. Edwards Deming~    |
    |____________________________________________________________________________|
*/