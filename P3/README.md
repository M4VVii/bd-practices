<div align="center">

# Del Modelo EER al Modelo Relacional en PostgreSQL

</div>

<div align="center">
  <table>
    <tr>
      <td align="center" valign="middle">
        <img src="logos/ipn.webp" alt="Logo IPN" width="100">
      </td>
      <td align="center" valign="middle">
        <strong>INSTITUTO POLITÉCNICO NACIONAL</strong><br>
        <strong>ESCUELA SUPERIOR DE CÓMPUTO</strong><br><br>
        Ingeniería en Inteligencia Artificial<br>
        Bases de Datos — Práctica 3: Transformación EER a Relacional<br>
      </td>
      <td align="center" valign="middle">
        <img src="logos/escom.webp" alt="Logo ESCOM" width="140">
      </td>
    </tr>
  </table>
</div>

<div align="justify">

## 1. Descripción de la Práctica y Enfoque
Esta práctica aborda el ciclo completo de diseño e implementación relacional en **PostgreSQL 17** desde dos frentes complementarios: la construcción desde cero del esquema para el proyecto propio (**Trazabilidad MLOps**) y la ingeniería inversa y extensión de un almacén de datos real (**DWSismos**).

**El Problema:** Traducir un modelo Entidad-Relación Extendido (EER) hacia tablas físicas suele provocar pérdida de semántica (como jerarquías de especialización sin control de disyunción o entidades débiles mal identificadas). Por otro lado, en el proyecto asignado (`DWSismos`), el esquema estrella original carece de soporte para almacenar ejecuciones de aprendizaje automático y evaluar anomalías sísmicas espacio-temporales sin alterar los registros históricos.

**La Solución:** Se implementó una base de datos normalizada de **9 tablas** (`mlops_trazabilidad`) con restricciones declarativas estrictas (`PK`, `FK`, `UNIQUE`, `CHECK` y discriminador compuesto) validadas mediante casos positivos y negativos. Posteriormente, se diseñó una extensión no invasiva (`dwsismos_ia`) con **4 tablas nuevas** y **1 vista analítica** para integrar detecciones de **Isolation Forest** sobre celdas geográficas de $1^\circ \times 1^\circ$.

## 2. Autor y Enlaces del Proyecto
* **Valencia Villanueva Adrian (MAVV):** Diseño conceptual EER, mapeo relacional, implementación DDL/DML en PostgreSQL 17, configuración de contenedores Docker y extensión analítica sobre DWSismos.

🔗 **GitHub:** [M4VVii](https://github.com/M4VVii)  
🔗 **Issue Implementado (Propuesta de IA — Isolation Forest):** [Issue #2 — bd-practices](https://github.com/M4VVii/bd-practices/issues/2)

## 3. Índice de Entregables por Ejercicio

| Ejercicio | Tema | Entregable |
| :---: | :--- | :--- |
| **1** | Despliegue del gestor PostgreSQL 17 mediante Docker Compose | [`entorno/compose.yaml`](entorno/compose.yaml) |
| **2** | Inventario del EER del proyecto propio (MLOps) | [`proyecto-propio/inventario-eer.pdf`](proyecto-propio/inventario-eer.pdf) |
| **3, 4, 5 y 6.5** | Reglas de transformación 1 a 9 y preservación del significado | [`proyecto-propio/transformacion.pdf`](proyecto-propio/transformacion.pdf) |
| **6.1 y 6.2** | DDL en PostgreSQL con restricciones nombradas y pruebas | [`proyecto-propio/sql/esquema.sql`](proyecto-propio/sql/esquema.sql), [`proyecto-propio/sql/pruebas-de-restricciones.sql`](proyecto-propio/sql/pruebas-de-restricciones.sql) |
| **6.3** | Diagrama relacional físico exportado | [`proyecto-propio/diagrama-relacional.png`](proyecto-propio/diagrama-relacional.png) |
| **6.4** | Diccionario de datos completo | [`proyecto-propio/diccionario-de-datos.pdf`](proyecto-propio/diccionario-de-datos.pdf) |
| **7.1 y 7.2** | Reglas detrás de DWSismos y desviaciones respecto al EER | [`proyecto-asignado/analisis-del-esquema.pdf`](proyecto-asignado/analisis-del-esquema.pdf) |
| **7.3** | Comparación EER frente a relacional en cinco ejes | [`proyecto-asignado/comparacion-eer-relacional.pdf`](proyecto-asignado/comparacion-eer-relacional.pdf) |
| **8** | Cambio de esquema para salidas de Isolation Forest | [`proyecto-asignado/cambios/cambio-M4VVii.sql`](proyecto-asignado/cambios/cambio-M4VVii.sql), [`proyecto-asignado/cambios/cambio-M4VVii.pdf`](proyecto-asignado/cambios/cambio-M4VVii.pdf) |

## 4. Estructura de Carpetas
```text
📦 P3
 ┣ 📂 entorno/
 ┃ ┗ 📜 compose.yaml                            # Servicio PostgreSQL 17
 ┣ 📂 evidencias/                               # Capturas de ejecución en contenedores Docker y consola psql
 ┣ 📂 logos/                                    # Escudos institucionales
 ┣ 📂 proyecto-asignado/
 ┃ ┣ 📂 cambios/
 ┃ ┃ ┣ 📜 cambio-M4VVii.pdf                     # Propuesta técnica de detección de anomalías
 ┃ ┃ ┗ 📜 cambio-M4VVii.sql                     # Extensión DDL/DML y consultas de demostración
 ┃ ┣ 📜 analisis-del-esquema.pdf                # Auditoría estructural y brechas para IA en DWSismos
 ┃ ┗ 📜 comparacion-eer-relacional.pdf          # Contraste EER vs. Relacional en cinco ejes
 ┣ 📂 proyecto-propio/
 ┃ ┣ 📂 sql/
 ┃ ┃ ┣ 📜 esquema.sql                           # DDL en orden topológico con restricciones nombradas
 ┃ ┃ ┗ 📜 pruebas-de-restricciones.sql          # Datos semilla y suite de pruebas negativas/CASCADE
 ┃ ┣ 📜 diagrama-relacional.webp                # Diagrama físico generado desde PostgreSQL con DBeaver
 ┃ ┣ 📜 diccionario-de-datos.pdf                # Especificación de las 33 columnas y sus dominios
 ┃ ┣ 📜 inventario-eer.pdf                      # Catálogo de entidades, relaciones, atributos y jerarquía
 ┃ ┗ 📜 transformacion.pdf                      # Aplicación detallada de las Reglas 1 a 9
 ┗ 📜 README.md                                 # Documentación principal de la práctica
```

## 5. Resumen Técnico por Ejercicio

### Ejercicio 2 — Inventario del EER (Trazabilidad MLOps)
Catálogo completo del modelo conceptual: **4 entidades fuertes** (`EQUIPO`, `USUARIO`, `DATASET`, `MODELO_ML`), **2 entidades débiles** (`VERSION_MODELO`, `DESPLIEGUE`), **6 relaciones** con sus cardinalidades y participación, una jerarquía **disjunta y parcial** de `USUARIO` (`ESTUDIANTE` y `DOCENTE`) y la clasificación de los **19 atributos**.

### Ejercicios 3, 4, 5 y 6.5 — Transformación y Preservación del Significado
Aplicación paso a paso de las Reglas 1 a 9 obteniendo **9 tablas** normalizadas. En la Regla 9 se evaluaron las estrategias A, B y C, eligiendo la **Estrategia A** (tabla por supertipo y por subtipo) reforzada mediante una columna discriminadora `tipo_usuario` y una clave foránea compuesta `(id_usuario, tipo_usuario)` que garantiza la disyunción de manera declarativa.

### Ejercicios 6.1, 6.2, 6.3 y 6.4 — DDL, Pruebas, Diagrama y Diccionario
* **`esquema.sql`:** Definición en orden topológico con restricciones nombradas (`pk_`, `fk_`, `uq_`, `ck_`) y políticas referenciales `ON UPDATE` / `ON DELETE` justificadas.
* **`pruebas-de-restricciones.sql`:** Carga de datos semilla válidos, ejecución de **11 casos negativos (`B1`–`B11`)** rechazados por el motor y validación transaccional de `ON DELETE CASCADE` revertida con `ROLLBACK`.
* **`diagrama-relacional.png` y `diccionario-de-datos.pdf`:** Diagrama físico exportado desde PostgreSQL mediante **DBeaver** y diccionario técnico que documenta las **33 columnas** del sistema.

### Ejercicio 7 — Auditoría de DWSismos
* **7.1 y 7.2:** Análisis tabla por tabla del esquema estrella (4 dimensiones y 1 tabla de hechos) e identificación de **9 desviaciones** respecto a una transformación EER estricta (jerarquía disuelta sin discriminador, atributos compuestos aplanados, estados desnormalizados, entidad débil como dimensión independiente, claves subrogadas, métricas derivadas, tabla de hechos sin PK, ausencia de `CHECK` y `PLACA_TECTONICA` sin entidad).
* **7.3:** Matriz comparativa entre el modelo EER y el relacional en cinco ejes estructurales, ilustrada con ejemplos de ambos proyectos.

### Ejercicio 8 — Extensión de IA (Isolation Forest sobre DWSismos)
Implementa la propuesta documentada en el **Issue #2**. Debido a que `indice_zscore` en `dim_economia` es estático por estado y `dim_sismos` presenta valores vacíos en `estado`, el cambio incorpora un esquema espacio-temporal por celdas de $1^\circ \times 1^\circ$ al mes para priorizar actividad sísmica inusual mediante **Isolation Forest** (con z-score robusto MAD como referencia).

El script agrega **4 tablas** y la vista `vw_sismo_celda_mes` sin alterar `fact_impacto_sismos_imputed` ni sus **557 registros** históricos:

| Objeto | Rol | Regla | Clave Primaria |
| :--- | :--- | :---: | :--- |
| `dim_celda` | Cuadrícula geográfica de $1^\circ \times 1^\circ$ (`93` celdas pobladas) | 1 | `id_celda` |
| `dim_modelo_ml` | Versión del modelo e hiperparámetros (`JSONB`) | 1 | `id_modelo` |
| `fact_actividad_celda_mes` | Métricas sísmicas mensuales por celda (`415` ventanas) | 8 | `(id_celda, anio, mes)` |
| `fact_anomalia` | Puntaje `score`, bandera `es_anomalia` y `fecha_deteccion` | 5 | `(id_celda, anio, mes, id_modelo)` |

Al ejecutar las consultas de demostración sobre `dwsismos_ia`, el modelo identificó como evento más anómalo el sismo de Jalisco de junio de 1932 (`id_celda = 58`, magnitud $M = 8.2$, `score = -0.025000`), cruzando los puntajes directamente con `dim_sismos` y `dim_zonas`.

## 6. Instalación y Ejecución Local

**Requisitos Previos:**
* [Docker](https://www.docker.com/) y Docker Compose v2+
* Cliente `psql` o [DBeaver](https://dbeaver.io/) *(opcional, para inspección visual)*

**Pasos para ejecutar:**
1. Clonar el repositorio y ubicarse en la carpeta de la práctica:
   ```bash
   git clone https://github.com/M4VVii/bd-practices.git
   cd bd-practices/P3
   ```
2. **Proyecto propio (`mlops_trazabilidad` — Puerto `5434`):**
   * Crear el archivo privado `entorno/.env` (ignorado por Git) con las credenciales del contenedor:
     ```env
     POSTGRES_USER=usuario
     POSTGRES_PASSWORD=contrasena
     POSTGRES_DB=mlops_trazabilidad
     POSTGRES_PORT=5434
     ```
   * Levantar el servicio, crear el esquema y correr la suite de pruebas:
     ```bash
     cd entorno && docker compose up -d && cd ..
     docker exec -i pg_mlops sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -v ON_ERROR_STOP=1' < proyecto-propio/sql/esquema.sql
     docker exec -i pg_mlops sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"' < proyecto-propio/sql/pruebas-de-restricciones.sql
     ```
3. **Proyecto asignado (`DWSismos` $\rightarrow$ `dwsismos_ia` — Puerto `5433`):**
   * Iniciar el contenedor del almacén sísmico, crear una copia aislada de la base de datos y aplicar la extensión:
     ```bash
     docker start seismic-data-visualization-system-db-1
     docker exec -it seismic-data-visualization-system-db-1 psql -U postgres -c "CREATE DATABASE dwsismos_ia TEMPLATE datawarehouse;"
     docker exec -i seismic-data-visualization-system-db-1 psql -U postgres -d dwsismos_ia < proyecto-asignado/cambios/cambio-M4VVii.sql
     ```

**Notas de ejecución:**
* **`pruebas-de-restricciones.sql`:** No debe ejecutarse con `ON_ERROR_STOP`, ya que la Parte B contiene 11 inserciones inválidas diseñadas para verificar que PostgreSQL rechace cada violación y continúe con la siguiente prueba.
* **Convivencia de contenedores:** Ambos entornos operan de forma independiente en puertos distintos (`5434` para MLOps y `5433` para DWSismos), permitiendo validar ambos esquemas simultáneamente.

## 7. Pruebas y Validación
La integridad de ambos esquemas fue verificada en entorno contenerizado y documentada en `evidencias/`:
* **Validación declarativa en MLOps:** Comprobación de llaves foráneas inexistentes, rangos de precisión $[0, 1]$, unicidad de nombres y boletas, formato de boleta mediante expresiones regulares, disyunción de subtipos (`ESTUDIANTE` vs. `DOCENTE`), bloqueo de borrado (`RESTRICT`) y propagación transaccional (`CASCADE` + `ROLLBACK`).
* **Validación analítica en DWSismos:** Verificación de cero alteraciones sobre los **557 registros** originales de `fact_impacto_sismos_imputed` y trazabilidad completa desde cada puntaje en `fact_anomalia` hacia los eventos sísmicos y entidades federativas correspondientes.

## 8. Declaración de Uso de Inteligencia Artificial
En estricto cumplimiento de las normas de integridad académica, **todo el diseño conceptual del modelo EER, las decisiones de mapeo relacional, la selección de casos de prueba y la ejecución sobre contenedores locales fueron realizados y validados directamente por el autor**.

Se utilizaron modelos de lenguaje —**Claude** (Anthropic) y **Gemini** (Google)— exclusivamente como **asistentes de apoyo metodológico** en:
1. **Revisión de la auditoría de reglas EER-Relacional:** Contraste técnico de las decisiones de diseño frente a las Reglas 1 a 9.
2. **Revisión de sintaxis SQL e infraestructura:** Verificación de restricciones nombradas en PostgreSQL 17 y parametrización genérica de `compose.yaml`.
3. **Revisión de redacción técnica:** Claridad, ortografía y estructura de los entregables escritos.

## 9. Referencias
* [Documentación oficial de PostgreSQL 17](https://www.postgresql.org/docs/17/) — Referencia de sintaxis DDL, restricciones declarativas y tipos `JSONB` / `TIMESTAMPTZ`.
* [Documentación oficial de DBeaver](https://dbeaver.com/docs/dbeaver/) — Herramienta utilizada para la inspección de esquemas y exportación del diagrama relacional físico.
* **Elmasri, R., & Navathe, S. B. (2016).** *Fundamentals of database systems* (7th ed.). Pearson.
* **Liu, F. T., Ting, K. M., & Zhou, Z.-H. (2008).** Isolation forest. *2008 Eighth IEEE International Conference on Data Mining*, 413–422. https://doi.org/10.1109/ICDM.2008.17
* **Silberschatz, A., Korth, H. F., & Sudarshan, S. (2020).** *Database system concepts* (7th ed.). McGraw-Hill Education.

</div>