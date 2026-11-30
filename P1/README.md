<div align="center">

# Práctica 1: Modelo Entidad-Relación

</div>

<div align="center">
  <table>
    <tr>
      <td align="center" valign="middle">
        <img src="../logos/ipn.webp" alt="Logo IPN" width="100">
      </td>
      <td align="center" valign="middle">
        <strong>INSTITUTO POLITÉCNICO NACIONAL</strong><br>
        <strong>ESCUELA SUPERIOR DE CÓMPUTO</strong><br><br>
        Ingeniería en Inteligencia Artificial<br>
        Bases de Datos — Práctica 1: Modelo Entidad-Relación<br>
      </td>
      <td align="center" valign="middle">
        <img src="../logos/escom.webp" alt="Logo ESCOM" width="140">
      </td>
    </tr>
  </table>
</div>

<div align="justify">

## 1. Datos de Identificación
* **Alumno:** Valencia Villanueva Adrian ([M4VVii](https://github.com/M4VVii))
* **Boleta:** `2026630144`
* **Grupo:** `3BV1`
* **Carrera:** Ingeniería en Inteligencia Artificial
* **Unidad de Aprendizaje:** Bases de Datos
* **Docente:** Hurtado Avilés Gabriel

## 2. Descripción de la Práctica y Enfoque
Esta práctica establece la infraestructura técnica de trabajo para todo el semestre y aborda los fundamentos conceptuales del diseño de bases de datos.

**El Problema:** Desarrollar proyectos de datos sin control de versiones ni entornos reproducibles provoca pérdida de historial, conflictos entre colaboradores y fallas de configuración entre equipos. Asimismo, modelar un sistema sin levantar requerimientos formales ni validar cardinalidades deriva en esquemas ambiguos o incapaces de rastrear la procedencia de la información.

**La Solución:** Se estructuró un flujo de trabajo profesional basado en **Git/GitHub** (ramas aisladas y revisión por *Pull Requests*) junto con un gestor **PostgreSQL 16** contenerizado mediante **Docker Compose** con almacenamiento persistente. Sobre esta base se documentaron los fundamentos teóricos de los SGBD, tres artículos científicos arbitrados y el modelo Entidad-Relación completo para un **Sistema de Trazabilidad de Modelos de Machine Learning**.

## 3. Índice de Entregables

| Ejercicio | Tema | Entregable |
| :---: | :--- | :--- |
| **1 (Parte A)** | Investigación: Control de versiones con Git y GitHub | [Sección 5 de este `README.md`](#5-ejercicio-1-parte-a--investigación-control-de-versiones-con-git-y-github) |
| **1 (Parte B)** | Práctica: Historial de commits, ramas y Pull Request fusionado | [`evidencias/git/`](evidencias/git/) |
| **2 (Parte A)** | Investigación: Sistemas gestores en contenedores Docker | [Sección 6 de este `README.md`](#6-ejercicio-2-parte-a--investigación-el-sistema-gestor-en-un-contenedor-docker) |
| **2 (Parte B)** | Práctica: PostgreSQL 16 en Docker Compose y prueba de persistencia | [`entorno/compose.yaml`](entorno/compose.yaml), [`evidencias/docker/`](evidencias/docker/) |
| **3** | Investigación: Fundamentos y arquitecturas de bases de datos | [`docs/investigacion-bases-de-datos.pdf`](docs/investigacion-bases-de-datos.pdf) |
| **4** | Estado del arte: Tres artículos científicos arbitrados | [`docs/estado-del-arte.pdf`](docs/estado-del-arte.pdf) |
| **5** | Caso de estudio, entrevista simulada y modelo Entidad-Relación | [`docs/caso-de-estudio.pdf`](docs/caso-de-estudio.pdf), [`modelo/diagrama-er.webp`](modelo/diagrama-er.webp) |

## 4. Estructura de Carpetas
```text
📦 P1
 ┣ 📂 docs/
 ┃ ┣ 📜 caso-de-estudio.pdf                     # Levantamiento, entrevista simulada y justificación ER
 ┃ ┣ 📜 estado-del-arte.pdf                     # Fichas arbitradas (TiDB, CockroachDB, Milvus) y comparativa
 ┃ ┗ 📜 investigacion-bases-de-datos.pdf        # Fundamentos SGBD, ANSI-SPARC, taxonomía y pipelines de IA
 ┣ 📂 entorno/
 ┃ ┗ 📜 compose.yaml                            # Servicio PostgreSQL 16
 ┣ 📂 evidencias/
 ┃ ┣ 📂 docker/                                 # Capturas de despliegue, conexión y prueba de persistencia
 ┃ ┗ 📂 git/                                    # Capturas de grafo de commits, ramas y Pull Request fusionado
 ┣ 📂 logos/
 ┃ ┣ 📜 escom.webp                              # Escudo institucional ESCOM
 ┃ ┗ 📜 ipn.webp                                # Escudo institucional IPN
 ┣ 📂 modelo/
 ┃ ┗ 📜 diagrama-er.webp                        # Diagrama Entidad-Relación en notación Chen
 ┗ 📜 README.md                                 # Documentación principal e investigaciones de los Ejercicios 1 y 2
```

## 5. Ejercicio 1 (Parte A) — Investigación: Control de Versiones con Git y GitHub

### 5.1 ¿Qué es un sistema de control de versiones y qué problema resuelve?
Un sistema de control de versiones (VCS) es una herramienta de software que registra de manera secuencial y trazable los cambios realizados sobre un conjunto de archivos a lo largo del tiempo. En un entorno de trabajo colaborativo, resuelve el problema de la sobrescritura accidental de código y la pérdida de trabajo, ya que permite que múltiples desarrolladores trabajen simultáneamente sobre el mismo proyecto manteniendo un historial auditado de quién realizó cada modificación, cuándo ocurrió y por qué se hizo, facilitando revertir hacia estados estables anteriores ante cualquier fallo.

### 5.2 Diferencia entre Git y GitHub
**Git** es el motor: un sistema de control de versiones distribuido de línea de comandos que se ejecuta localmente en la computadora del desarrollador para administrar el historial completo del proyecto, incluso sin conexión a internet. **GitHub**, en cambio, es una plataforma de alojamiento en la nube construida alrededor de Git que ofrece servidores remotos, interfaz web, control de acceso, seguimiento de incidencias (*Issues*) y herramientas de revisión de código (*Pull Requests*) para colaborar en equipo.

### 5.3 Conceptos clave y ejemplos prácticos

* **Repositorio:** Es el directorio estructurado del proyecto que contiene los archivos de trabajo junto con la base de datos interna oculta (`.git/`), donde se almacena todo el historial de cambios, ramas y etiquetas.
  * *Ejemplo:* La carpeta `P1/` de esta práctica, inicializada con `git init` y vinculada a su repositorio remoto en GitHub.

* **Confirmación (`commit`):** Es una instantánea inmutable del estado de los archivos preparados en un momento dado, identificada por un *hash* SHA-1 único y acompañada de un mensaje descriptivo.
  * *Ejemplo:* Registrar la configuración inicial de PostgreSQL mediante:
    ```bash
    git add entorno/compose.yaml
    git commit -m "chore(p1): agregar configuracion de PostgreSQL 16 en Docker Compose"
    ```

* **Rama (`branch`):** Es un apuntador móvil hacia una secuencia independiente de confirmaciones que permite desarrollar nuevas tareas o experimentos de forma aislada sin alterar la línea principal estable (`main`).
  * *Ejemplo:* Crear una rama dedicada para construir el diagrama conceptual:
    ```bash
    git checkout -b feat/diagrama-er
    ```

* **Fusión (`merge`):** Es la operación mediante la cual Git integra los cambios confirmados en una rama secundaria dentro de otra rama destino (habitualmente `main`), unificando ambas historias mediante un avance rápido (*fast-forward*) o generando un *commit* de fusión.
  * *Ejemplo práctico:* Una vez terminado y probado el archivo `entorno/compose.yaml` dentro de la rama `feat/entorno-docker`, regreso a `main` e integro sus cambios:
    ```bash
    git checkout main
    git merge feat/entorno-docker
    # Salida esperada: Merge made by the 'ort' strategy.
    ```

* **Conflicto de fusión (`merge conflict`):** Ocurre durante una operación de `merge` cuando dos ramas divergentes han modificado exactamente las mismas líneas de un mismo archivo (o una rama eliminó un archivo que la otra modificó). Git detiene la integración automática e inserta marcadores visuales dentro del archivo afectado para que el desarrollador decida manualmente qué cambios conservar antes de confirmar la resolución.
  * *Ejemplo práctico:* Supongamos que en `main` se configuró el puerto `5432` en `compose.yaml`, mientras que en `feat/puerto-alterno` se cambió esa misma línea a `5433`. Al ejecutar `git merge feat/puerto-alterno`, Git pausa la fusión y marca el archivo así:
    ```yaml
    ports:
    <<<<<<< HEAD
      - "5432:5432"
    =======
      - "5433:5432"
    >>>>>>> feat/puerto-alterno
    ```
    Para resolverlo, edito el archivo dejando la configuración definitiva (`- "${POSTGRES_PORT:-5433}:5432"`), elimino los marcadores `<<<<<<<`, `=======` y `>>>>>>>`, y finalizo la fusión:
    ```bash
    git add entorno/compose.yaml
    git commit -m "fix(p1): resolver conflicto de puertos en compose.yaml"
    ```

* **Pull Request (`PR`):** Es una solicitud formal en plataformas como GitHub para proponer que los *commits* publicados en una rama secundaria sean revisados e integrados hacia una rama base (como `main`). El PR abre un espacio donde otros integrantes pueden inspeccionar línea por línea las diferencias (*diff*), dejar comentarios, solicitar correcciones y aprobar la fusión una vez validada.
  * *Ejemplo práctico:* Tras subir la rama `docs/estado-del-arte` con `git push -u origin docs/estado-del-arte`, abro un Pull Request en GitHub hacia `main` titulado *"docs(p1): agregar fichas de artículos arbitrados y comparativa"*, describo las fuentes agregadas y, una vez verificada la redacción y enlaces DOI, pulso **Merge pull request** para incorporar los PDFs al historial principal.

* **Archivo `.gitignore`:** Es un archivo de texto plano ubicado en la raíz del repositorio que especifica patrones de archivos o directorios que Git debe omitir deliberadamente para evitar subir secretos, credenciales o archivos temporales.
  * *Ejemplo:* Incluir `entorno/.env` en `.gitignore` para proteger las contraseñas locales de PostgreSQL.

* **Archivo `README.md`:** Es el documento de portada en formato Markdown que presenta el propósito del proyecto, su estructura, los requisitos de instalación y las evidencias principales.
  * *Ejemplo:* Este mismo archivo `P1/README.md`, que centraliza el índice y la documentación de la práctica.

### 5.4 Flujo de trabajo basado en ramas y revisión por pares
Un flujo de trabajo basado en ramas (*Feature Branch Workflow*) establece como regla fundamental que la rama principal (`main`) debe permanecer siempre estable y libre de errores. Cada nueva entrega, corrección o funcionalidad se desarrolla en una rama independiente creada a partir de `main`. Antes de fusionar esa rama de vuelta, los cambios se someten a revisión mediante un *Pull Request*, lo que permite detectar errores lógicos o de formato a tiempo, asegurar la calidad del repositorio y mantener trazabilidad completa del proceso de construcción.

## 6. Ejercicio 2 (Parte A) — Investigación: El Sistema Gestor en un Contenedor (Docker)

### 6.1 Contenedor frente a Máquina Virtual
Un **contenedor** es una unidad estándar de software que empaqueta una aplicación junto con sus bibliotecas y dependencias, ejecutándose como un proceso aislado en el espacio de usuario que comparte directamente el núcleo (*kernel*) del sistema operativo anfitrión. Gracias a ello, los contenedores ocupan pocos megabytes y arrancan en fracciones de segundo. En contraste, una **máquina virtual (VM)** virtualiza el hardware completo mediante un hipervisor y requiere instalar un sistema operativo invitado íntegro por cada instancia, lo que implica un consumo elevado de memoria RAM, imágenes de varios gigabytes y tiempos de arranque considerablemente mayores.

### 6.2 Conceptos clave
* **Imagen:** Plantilla inmutable de solo lectura construida en capas que contiene el sistema base, binarios, configuraciones y dependencias necesarias para instanciar un servicio (por ejemplo, `postgres:16`).
* **Contenedor:** Instancia viva y aislada en ejecución creada a partir de una imagen, con su propia capa de escritura efímera y espacio de red.
* **Volumen:** Mecanismo administrado por Docker para almacenar datos persistentes en el sistema de archivos del anfitrión fuera del ciclo de vida del contenedor.
* **Puerto publicado:** Mapeo de red (`puerto_anfitrion:puerto_contenedor`, como `5433:5432`) que expone un servicio interno del contenedor hacia una interfaz de red de la máquina anfitriona.

### 6.3 Indispensabilidad del volumen en bases de datos
Por diseño, los contenedores son efímeros: cualquier cambio escrito dentro de su sistema de archivos interno reside en una capa temporal que se destruye por completo al ejecutar `docker rm` o al recrear el contenedor para actualizar la imagen. Si no se declara un volumen persistente (`pgdata:/var/lib/postgresql/data`), todas las bases de datos, tablas y registros almacenados se perderían irreversiblemente al eliminar el contenedor. Declarar el volumen desacopla los datos del motor de ejecución, garantizando que la base `practica1` sobreviva intacta tras detener, eliminar y volver a levantar el servicio.

## 7. Instalación y Ejecución Local (PostgreSQL 16)

**Requisitos Previos:**
* [Docker](https://www.docker.com/) y Docker Compose v2+
* Cliente `psql` o [DBeaver](https://dbeaver.io/) *(opcional, para inspección visual)*

**Pasos para ejecutar y verificar persistencia:**
1. Ubicarse en la carpeta `P1/entorno` y crear el archivo privado `.env` (ignorado por Git):
   ```env
   POSTGRES_USER=usuario
   POSTGRES_PASSWORD=contrasena
   POSTGRES_DB=practica1
   POSTGRES_PORT=5433
   ```
2. Levantar el contenedor en segundo plano y verificar la existencia de la base de datos:
   ```bash
   cd ~/Chambitas/BD/PRACTICES/P1/entorno
   docker compose up -d
   docker exec -it pg_practica1 psql -U tu_usuario -d postgres -c "\l"
   ```
3. Comprobar la persistencia recreando el contenedor sin eliminar el volumen `pgdata`:
   ```bash
   docker compose down
   docker compose up -d
   docker exec -it pg_practica1 psql -U tu_usuario -d practica1 -c "SELECT current_database();"
   ```

## 8. Declaración de Uso de Inteligencia Artificial
En estricto cumplimiento de las normas de integridad académica, **la selección de artículos científicos arbitrados, el diseño conceptual del modelo Entidad-Relación, el levantamiento de requerimientos y la ejecución de pruebas en Git y Docker fueron realizados y validados directamente por el autor**.

Se emplearon modelos de lenguaje —**Claude** (Anthropic) y **Gemini** (Google)— exclusivamente como **asistentes de apoyo metodológico** en:
1. **Revisión de redacción y formato:** Claridad expositiva, estructura de tablas comparativas y verificación de citas en formato APA.
2. **Revisión de la auditoría de modelado conceptual:** Contraste de cardinalidades y participación entre entidades en el caso de estudio.
3. **Parametrización de infraestructura:** Revisión de buenas prácticas en `compose.yaml` y aislamiento de variables sensibles en `.env`.

</div>