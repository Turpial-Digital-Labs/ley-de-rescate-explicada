# ADR-0003: Ingesta en Python sobre el pipeline existente, sustituyendo PyMuPDF (AGPL)

- **Estado:** aceptado
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-01, RF-02, RF-20, RNF-10, RNF-11, RNF-12, RNF-13

## Contexto

Los textos oficiales del proyecto de ley están en PDF: los de la Gaceta y los de la ficha de la Cámara. Son documentos en español, algunos con tablas (tarifas, UVT) y otros posiblemente escaneados (de 10 a 15 MB). El prompt pedía decidir entre Node y Python según la calidad de la extracción.

Mientras corría la Fase 0, el autor entregó un pipeline en Python ya escrito, `pipeline/`, con un anexo que dice "no lo reescribas" (ver `docs/PROMPT-ANEXO-FUENTES.md`). El pipeline incluye:
- cliente HTTP respetuoso;
- fuentes A1, A2, B5 y D1;
- separación del articulado;
- alineación entre versiones por contenido;
- normalización con modelo.

**Evaluación del pipeline hecha en F0** (sin ejecutarlo contra los sitios oficiales):

| Aspecto | Resultado | Evidencia |
|---|---|---|
| Pruebas | **17 de 17 pasan** en 6,5 s (Python 3.14.7, en un venv fuera de OneDrive) | `pytest -q`, ejecutado el 2026-12-17 |
| Instalación documentada | ❌ `pip install -e ".[dev]"` **falla**: setuptools encuentra dos paquetes de primer nivel (`data` y `pipeline`) y `pyproject.toml` no declara cuál usar | Salida de pip, 2026-12-17 |
| Versiones fijadas | ❌ Las dependencias usan `>=` (httpx, bs4, pydantic, pymupdf, rapidfuzz). Incumple RNF-11 | `pipeline/pyproject.toml` |
| Licencias | ⚠️ PyMuPDF es **AGPL-3.0** (o licencia comercial de Artifex). El repositorio es MIT | `gh api repos/pymupdf/PyMuPDF` → AGPL-3.0 |
| Scraping respetuoso | ✅ User-Agent configurable, 3 s mínimos entre peticiones al mismo host, timeout de 60 s, backoff exponencial con tope de 60 s | `pipeline/pipeline/config.py`, `http.py` |
| Uso del modelo | ✅ Solo donde las reglas no alcanzan, con salida restringida por esquema y caché; Ollama por defecto | `pipeline/pipeline/normalize/llm.py` |

## Opciones consideradas

Detalle en el inventario de datos, IA y hosting, §1.

| Opción | A favor | En contra |
|---|---|---|
| **Python con el pipeline existente** | Ya existe y está probado. El ecosistema Python es claramente superior para tablas en PDF (Docling, pdfplumber, camelot) | Es un segundo lenguaje en el monorepo |
| Reescribir en Node/TS | Un solo lenguaje | La única opción Node con tablas reales (OpenDataLoader) exige Java 11+; contradice el anexo del autor |

Para el motor de PDF dentro de Python:

| Opción | Licencia | Comentario |
|---|---|---|
| PyMuPDF (actual) | AGPL-3.0 | Rápida. La AGPL contamina cualquier distribución combinada (por ejemplo, una imagen Docker) |
| **pdfplumber 0.11.11** | MIT | Determinista, con coordenadas; buena para texto y para tablas con bordes; no hace OCR |
| **Docling 2.159.1** | MIT | Entiende el diseño de la página y las tablas, con OCR; pesado (modelos de layout en CPU) |
| pypdf 7.4.1 | BSD-3 | Solo texto plano |

## Decisión

1. **Ingesta en Python**, conservando la arquitectura y las pruebas del pipeline del autor. Es el único componente Python del monorepo y entrega YAML/JSON validados contra los esquemas compartidos (ADR-0006).
2. **Se reemplaza PyMuPDF** en `pipeline/pipeline/extract/pdf.py`, que es un módulo aislado de unos 3 KB:
   - motor principal: **pdfplumber** para PDF con capa de texto;
   - motor de respaldo: **Docling** para tablas sin bordes y documentos escaneados.

   El reemplazo se hace con TDD en F1: primero una prueba de regresión que fije la salida actual sobre PDF reales, luego el cambio de motor. Si en F1 se mide que pdfplumber pierde más del 1 % de los artículos frente a PyMuPDF, este ADR se reabre: la alternativa es aislar PyMuPDF en un contenedor de ingesta que no se distribuya.
3. **F1 corrige antes de usarlo:**
   - el empaquetado de `pyproject.toml` (declarar `packages`);
   - versiones exactas con lockfile (`uv lock` o `pip-tools`, a decidir al implementar);
   - umbral de cobertura del 90 %;
   - timeout de conexión de 30 s (RNF-12).
4. El código del pipeline **no se incluye en el repositorio durante F0**: entra en el primer commit de F1, después de una revisión del `revisor-codigo`.

## Consecuencias

- El CI necesita dos ecosistemas (Node y Python). Se mitiga con jobs separados y con contenedores fijados.
- Docling agrega peso (modelos de layout de cientos de MB). Solo se usa en la ingesta, nunca en el sitio ni en el Docker del ciudadano.

## Objeción del contradictor

## Respuesta
