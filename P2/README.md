<div align="center">

<table>
  <tr>
    <td align="center" width="150">
      <img src="../logos/ipn.webp" alt="Logo IPN" width="85">
    </td>
    <td align="center">
      <strong>INSTITUTO POLITÉCNICO NACIONAL</strong><br>
      <strong>ESCUELA SUPERIOR DE CÓMPUTO (ESCOM)</strong><br>
      <em>Ingeniería en Inteligencia Artificial</em><br><br>
      <strong>Unidad de Aprendizaje:</strong> Bases de Datos<br>
      <strong>Práctica 2:</strong> Modelo Entidad-Relación Extendido (EER) e Ingeniería Inversa<br>
      <strong>Docente:</strong> Hurtado Avilés Gabriel<br>
      <strong>Autor:</strong> Adrián Valencia Villanueva (<a href="https://github.com/M4VVii">@M4VVii</a>)
    </td>
    <td align="center" width="150">
      <img src="../logos/escom.webp" alt="Logo ESCOM" width="95">
    </td>
  </tr>
</table>

# Práctica 2: Modelo Entidad-Relación Extendido (EER) e Ingeniería Inversa

</div>

<div align="justify">

## 1. Objetivo de la Práctica

Evolucionar el diseño conceptual de la Práctica 1 aplicando los conceptos del **Modelo Entidad-Relación Extendido (EER)** bajo la notación de Peter Chen. Esta práctica demuestra el dominio sobre reglas de negocio complejas mediante la implementación de jerarquías de herencia (superclases/subclases), entidades débiles con dependencias de existencia, participación total y restricciones estructurales explícitas `(min, max)`. Adicionalmente, se aplican técnicas de ingeniería inversa sobre un sistema en producción.

## 2. Estructura del Repositorio

El directorio `P2/` está organizado conforme a la rúbrica institucional:

```text
📦 P2
 ┣ 📂 articulos/
 ┃ ┗ 📜 resumenes.pdf                      # Resúmenes analíticos de 3 artículos sobre BD.
 ┣ 📂 exposicion/
 ┃ ┗ 📜 presentacion.pdf                   # Presentación para la defensa técnica de la práctica.
 ┣ 📂 propuestas/
 ┃ ┗ 📜 propuestas-de-mejora.pdf           # Propuestas para una futura integración.
 ┣ 📂 proyecto-asignado/
 ┃ ┣ 🖼️ evidencias/                        # Capturas del arranque, de la aplicación y de la consulta.
 ┃ ┣ 📜 correspondencia-con-el-esquema.pdf # Auditoría, ingeniería inversa y hallazgos.
 ┃ ┣ 🖼️ eer.webp                           # Diagrama conceptual inferido del sistema de sismos.
 ┃ ┗ 📜 levantamiento.md                   # Bitácora de clonación, ejecución y consultas SQL.
 ┣ 📂 proyecto-propio/
 ┃ ┣ 🖼️ eer-chen.webp                      # Diagrama EER final (Notación Chen).
 ┃ ┣ 🖼️ eer-crows-feet.webp                # Esquema relacional lógico (Crow's Feet).
 ┃ ┗ 📜 requisitos-ampliados.pdf           # Justificación de las nuevas reglas del modelo.
 ┗ 📜 README.md
```

## 3. Desglose de Entregables

### 3.1 Proyecto Propio (Sistema de Trazabilidad Machine Learning)

Se amplió el caso de estudio original para gestionar el ciclo de vida de los modelos de inteligencia artificial (documentado en [`proyecto-propio/requisitos-ampliados.pdf`](proyecto-propio/requisitos-ampliados.pdf), [`proyecto-propio/eer-chen.webp`](proyecto-propio/eer-chen.webp) y [`proyecto-propio/eer-crows-feet.webp`](proyecto-propio/eer-crows-feet.webp)), integrando las siguientes características del Modelo EER:

* **Jerarquía de Especialización (Disjunta):** La superclase `USUARIO` se dividió en los subtipos `ESTUDIANTE` y `DOCENTE`, heredando identificadores base pero manteniendo atributos exclusivos.
* **Entidades Débiles:** Se modelaron `VERSION_MODELO` (dependiente de `MODELO_ML`) y `DESPLIEGUE` (dependiente de `VERSION_MODELO`) utilizando rectángulos dobles y claves parciales punteadas.
* **Notación de Cardinalidad Exacta:** Implementación de métricas `(min, max)` en todas las conexiones conceptuales y líneas dobles para denotar la participación total obligatoria de las entidades débiles.

### 3.2 Proyecto Asignado (Caso de Estudio: Sismos)

Se aplicó ingeniería inversa al esquema relacional proporcionado, clonando el entorno y realizando pruebas directas sobre la base de datos PostgreSQL (documentado en [`proyecto-asignado/levantamiento.md`](proyecto-asignado/levantamiento.md), [`proyecto-asignado/eer.webp`](proyecto-asignado/eer.webp) y [`proyecto-asignado/correspondencia-con-el-esquema.pdf`](proyecto-asignado/correspondencia-con-el-esquema.pdf)). Se generó una **tabla de correspondencia** detallada y se identificaron fallas sistémicas críticas en la extracción de datos (ETL) que provocan el descarte masivo de registros sísmicos al omitir los estados de la República Mexicana.

### 3.3 Investigación y Análisis

Lectura, análisis y síntesis de tres artículos académicos relacionados con el diseño e implementación de Bases de Datos, compilados en [`articulos/resumenes.pdf`](articulos/resumenes.pdf) y sintetizados para su defensa en [`exposicion/presentacion.pdf`](exposicion/presentacion.pdf).

### 3.4 Propuestas de Mejora

Elaboración de tres propuestas de mejora documentadas en [`propuestas/propuestas-de-mejora.pdf`](propuestas/propuestas-de-mejora.pdf) y registradas como *issues* en este repositorio, incluyendo una orientada a la integración de modelos de Machine Learning (detección de anomalías) basándose en los datos sísmicos actuales.

## 4. Datos Administrativos e Integridad Académica

| Concepto | Detalle / Enlace |
| :--- | :--- |
| **Proyecto Asignado** | Sistema de Visualización de Datos Sísmicos de México |
| **Repositorio Original Analizado** | [gabrielhuav/DWSismos — Seismic Data Visualization System for Mexico](https://github.com/gabrielhuav/DWSismos) (gabrielhuav, 2026) |
| **Dirección del Fork (Clonación)** | [M4VVii/Seismic-Data-Visualization-System](https://github.com/M4VVii/Seismic-Data-Visualization-System) |
| **Confirmación (*Commit*) en Funcionamiento** | [`8569667`](https://github.com/M4VVii/Seismic-Data-Visualization-System/commit/8569667cf4f46fab640dba3f82a7b324ca7efaf7) |
| **Issues de Propuestas de Mejora** | • [Propuesta 1 (Issue #2)](https://github.com/M4VVii/bd-practices/issues/2)<br>• [Propuesta 2 (Issue #3)](https://github.com/M4VVii/bd-practices/issues/3)<br>• [Propuesta 3 — Machine Learning (Issue #4)](https://github.com/M4VVii/bd-practices/issues/4) |

> **Declaración de Integridad Académica (Uso de IA):** Se utilizó un asistente de inteligencia artificial (Gemini) estrictamente como apoyo para la revisión ortotipográfica, validación del formato Markdown y estructuración de los documentos de texto, manteniendo la autoría original de todo el análisis técnico, modelado de datos e ingeniería inversa.

</div>