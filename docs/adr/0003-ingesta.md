# ADR-0003: Ingesta en Python sobre el pipeline existente; motor de PDF decidido por benchmark (PyMuPDF se mantiene para la primera publicación)

- **Estado:** aceptado tras objeción (Python sobre el pipeline del autor) · **propuesto** (motor de PDF, hasta el benchmark B.1)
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

> **Enmendada por la Respuesta (2026-12-17).** El punto 2 ("se reemplaza PyMuPDF") **no está vigente**. PyMuPDF se mantiene para la primera publicación porque no se distribuye ni se ofrece como servicio en red. El motor y el respaldo de OCR (por página) se deciden con el benchmark B.1 sobre 3 PDF reales. La tarea "1.4" del plan anterior corresponde ahora a B.1, fuera de la ruta crítica. El commit de línea base en A.3 **excluye la semilla de Croma**. Lea la Respuesta para el detalle.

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

Revisión del 2026-12-17 contra `inventario-datos-ia-hosting.md` §1 y riesgo 7, `F0-hechos-de-partida.md` (limitaciones) y el código de `pipeline/`.

1. **El motor de PDF se eligió sin abrir un solo PDF real.** La verificación lo dice: "los PDF de más de 10 MB no se pudieron leer en esta pasada". El inventario pedía validar con un PDF real de la Gaceta "antes del ADR" y proponía un benchmark con 2 o 3 Gacetas (riesgo 7). El ADR se aceptó sin ese benchmark. pdfplumber no hace OCR: si las ponencias de 10–15 MB son escaneadas (hipótesis del README del pipeline, "Pendiente" 2), pdfplumber extrae cero caracteres y todo cae en el motor de respaldo, que pasa a ser el principal.
   - *Riesgo:* la decisión central de la ingesta descansa en un supuesto no medido, en la tarea más incierta de la ruta crítica (1.4 y 1.6).
   - *Lo resuelve:* antes de la tarea 1.4, medir en los tres PDF reales (radicado, texto aprobado en 1er debate y ponencia mayoritaria de 2º debate): porcentaje de páginas con capa de texto, artículos detectados con cada motor y tablas de tarifas reconocidas. El estado del ADR debe ser "propuesto" hasta tener esos números.

2. **El respaldo de OCR del ADR no es el que está en el código, y el código no detecta documentos mixtos.** El ADR dice que Docling cubre los escaneados. `pipeline/pipeline/extract/pdf.py` usa ocrmypdf con Tesseract en español, y `necesita_ocr` decide por documento completo: solo hace OCR si el 50 % o más de las páginas vienen vacías. Un documento mixto (texto con anexos de tablas escaneadas, pliegos de modificaciones escaneados o páginas de firmas) no pasa por OCR y pierde esas páginas sin avisar. Además ocrmypdf depende de Ghostscript, que se distribuye bajo AGPL: si el motivo para sacar PyMuPDF es la AGPL, el respaldo actual tiene el mismo problema.
   - *Riesgo:* artículos o tablas que faltan sin ningún aviso, y una incoherencia de licencias.
   - *Lo resuelve:* un solo respaldo decidido (Docling u ocrmypdf), con la licencia de toda la cadena revisada; detección de OCR por página, no por documento; una prueba con un PDF mixto entre los fixtures.

3. **El argumento de la AGPL está sobredimensionado y el reemplazo mete trabajo en la ruta crítica.** La AGPL obliga cuando se distribuye el programa o cuando una versión modificada se ofrece como servicio en red. El pipeline corre en CI y en la máquina del autor, no se ofrece como servicio, y este mismo ADR dice que la ingesta nunca va en el Docker del ciudadano. Cambiar el motor no es "reescribir el pipeline" (la decisión del autor se respeta), pero cuesta de 0,5 a 1 día y trae riesgo de regresión justo en la semana en que el sitio vale más.
   - *Riesgo:* gastar el tiempo más escaso del proyecto en un riesgo legal que quizá no existe.
   - *Lo resuelve:* un análisis de licencia explícito: ¿se distribuye algún binario o imagen que contenga PyMuPDF? ¿Se expone como servicio en red? Si las dos respuestas son no, el reemplazo se pasa a después de la primera publicación, con una nota en `pipeline/README.md`. Si alguna es sí, el reemplazo se mantiene, pero fuera de la ruta crítica de publicación.

4. **La evidencia se afirma, no se archiva, y el código del autor está fuera de control de versiones.** No hay en el repositorio ninguna salida guardada de "17 de 17 pasan" ni de "pip install falla". El pipeline está excluido con `.git/info/exclude`, que es una exclusión local no compartida, así que hoy vive solo en una carpeta sincronizada por OneDrive, sin historial.
   - *Riesgo:* perder la línea base del código del autor (por un conflicto de sincronización o un borrado) y no poder demostrar qué cambió F1 respecto de lo entregado.
   - *Lo resuelve:* guardar con fecha las salidas de `pytest -q` y de `pip install -e ".[dev]"` en `docs/gates/evidencia/`; además, una copia fiel del pipeline tal como llegó, con su hash, en una rama `import/pipeline-autor` o en un archivo fuera de OneDrive, para que F1 se revise como diff contra esa línea base.

5. **El `User-Agent` no identifica a nadie.** `config.py` usa `+https://github.com/turpial-digital-labs`, que no es la URL del repositorio que aparece en `SECURITY.md` (`Turpial-Digital-Labs/ley-de-rescate-explicada`) ni es un contacto. `FUENTES-DE-DATOS.md` §3, regla 4, pide un "`User-Agent` con contacto". La Cámara reportó más de 300 000 ciberataques durante la plenaria.
   - *Riesgo:* que un administrador del sitio oficial bloquee a un cliente que no puede identificar.
   - *Lo resuelve:* un `User-Agent` con la URL real del repositorio y un correo o página de contacto, y una prueba en `test_http.py` que lo compruebe.

## Respuesta

Se aceptan las 5 objeciones. **La decisión se enmienda**: se mantiene "ingesta en Python sobre el pipeline del autor", pero **el reemplazo de PyMuPDF deja de estar decidido**.

1. **Sin PDF real no hay decisión de motor.** El motor de PDF queda en estado **propuesto** hasta el benchmark B.1, sobre 3 PDF reales (radicado, texto aprobado en 1er debate, ponencia mayoritaria de 2º debate). El benchmark mide:
   - el porcentaje de páginas con capa de texto;
   - los artículos detectados por cada motor (PyMuPDF, pdfplumber, Docling);
   - las tablas de tarifas reconocidas.
2. **Un solo respaldo de OCR, por página.**
   - B.1 decide entre Docling y ocrmypdf, revisando la licencia de **toda** la cadena (incluido Ghostscript, que el contradictor señala como AGPL; se verifica en B.1).
   - La detección de OCR pasa a ser **por página**, con un PDF mixto entre los fixtures.
3. **La AGPL, en su justa medida.** El análisis explícito:
   - (a) ¿se distribuye un binario o una imagen con PyMuPDF? **No**: la ingesta corre en CI y en la máquina del autor y no entra al Docker del ciudadano (ADR-0008);
   - (b) ¿se ofrece como servicio en red? **No**.

   Por lo tanto **PyMuPDF se queda para la primera publicación**. Si algún día la ingesta entra en una imagen distribuida, el reemplazo vuelve a ser obligatorio. Esa salida (tarea 1.4 del plan anterior) también deja la ruta crítica.
4. **Evidencia y línea base.**
   - Las salidas de `pytest -v` (17 pasan) y de `pip install` (falla) están archivadas en [`docs/gates/evidencia/F0/`](../gates/evidencia/F0/).
   - La copia fiel del pipeline está fuera de OneDrive, con el hash SHA-256 de cada archivo, en [`pipeline-linea-base-sha256.txt`](../gates/evidencia/F0/pipeline-linea-base-sha256.txt).
   - En A.3 el pipeline entra al repo como un primer commit **idéntico a esa línea base**, para que F1 se revise como diff.
   - No se publica antes del cierre de F0 porque incluye una semilla de origen Croma, que no está aprobada (objeción general 5).
5. **User-Agent.** En A.3, con TDD: `ley-de-rescate-explicada/<versión> (+https://github.com/Turpial-Digital-Labs/ley-de-rescate-explicada; contacto: <correo del autor>)`, con una prueba en `test_http.py`.

Estado: **aceptado tras objeción** (Python sobre el pipeline del autor) / **propuesto** (motor de PDF, hasta B.1).
