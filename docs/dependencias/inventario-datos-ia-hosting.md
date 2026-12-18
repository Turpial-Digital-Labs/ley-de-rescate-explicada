# Inventario de dependencias: datos, IA y hosting

> Consultado: 2026-12-17. Todos los datos vienen de consultas de ese día: `gh api` (estrellas, último push, licencia, último release), `npm view`, la API JSON de PyPI, la API de Hugging Face, las páginas de la biblioteca de Ollama, la API de Docker Hub o GHCR y las páginas oficiales de términos y documentación (URLs abajo). Ningún dato sale de memoria. Las estrellas son aproximadas y cambian a diario.
> Alcance: investigación de solo lectura. No se instaló nada ni se descargaron modelos. La calidad con tablas en español **no se midió**: se toma de la documentación de cada proyecto y debe validarse con un PDF real de la Gaceta del Congreso antes del ADR.

---

## 1. Extracción de texto y tablas de PDF (español)

### 1.1 Python

| # | Opción | Estrellas | Último release | Licencia | Datos clave | URL |
|---|---|---|---|---|---|---|
| 1 (recomendada) | **Docling** | ~72.1k | v2.159.1 (2026-12-16) | MIT | Entiende el diseño de la página (orden de lectura, estructura de tablas), OCR para escaneados y salida en Markdown/JSON. Python 3.10 a <4.0. Muy activo. Es pesado: usa modelos de layout, pero corre en CPU. | https://github.com/docling-project/docling · https://pypi.org/project/docling/ |
| 2 | **OpenDataLoader PDF** | ~30.5k | v2.7.0 (2026-12-17) | Apache-2.0 | Su propio README declara "0.928 table extraction accuracy" y modo local determinista (0.015 s/pág). Bounding boxes por elemento, útiles para las citas. **Requiere Java 11+** y Python 3.11+. Tiene SDK para Python, Node y Java. El OCR (80+ idiomas) solo está en el "hybrid mode". | https://github.com/opendataloader-project/opendataloader-pdf · https://pypi.org/project/opendataloader-pdf/ |
| 3 | **pdfplumber** (+ camelot como apoyo) | ~11.0k (camelot ~3.9k) | v0.11.11 (2026-11-21); camelot v2.2.0 (2026-11-21) | MIT / MIT | Liviano, determinista, con control fino por coordenadas. Las tablas salen de heurísticas de líneas: bien en tablas con bordes, peor sin ellos. No hace OCR. Camelot (Python ≥3.11) se especializa en tablas con modos lattice/stream. | https://github.com/jsvine/pdfplumber · https://github.com/camelot-dev/camelot |
| ✗ descartada | PyMuPDF | ~11.3k | 2.2 (2026-11-25) | **AGPL-3.0** o comercial (PyPI: "Dual Licensed - GNU AFFERO GPL 3.0 or Artifex Commercial") | Muy rápida, pero AGPL obligaría a liberar el código que la use en un servicio en red, o a comprar licencia. | https://github.com/pymupdf/PyMuPDF |
| ⚠ con cuidado | MinerU | ~85.4k | 4.4.6 (2026-12-13) | "MinerU Open Source License" = Apache-2.0 + términos adicionales | **Cambió de licencia varias veces en 2026** (commits del 20-mar, 28-mar, 14-abr y 17-abr). Hoy exige atribución visible si se ofrece un servicio en línea y licencia comercial por encima de 100 M de MAU o 20 M USD/mes. No es Apache "limpio". | https://github.com/opendatalab/MinerU |

Referencia extra: pypi `pypdf` 7.4.1 (BSD-3-Clause), solo para texto plano.

### 1.2 Node / TypeScript

| # | Opción | Estrellas | Último release | Licencia | Datos clave | URL |
|---|---|---|---|---|---|---|
| 1 (recomendada) | **@opendataloader/pdf** | ~30.5k (repo compartido) | 2.7.0 (2026-12-17) | Apache-2.0 | Es el mismo motor que la opción Python 2. Es la única opción JS con extracción de tablas "de verdad". Depende de **Java 11+** en la máquina y en CI. | https://www.npmjs.com/package/@opendataloader/pdf |
| 2 | **pdfjs-dist** (Mozilla PDF.js) | ~54.3k | v6.5.438 (2026-11-01) | Apache-2.0 | Base de casi todo el ecosistema JS. Entrega texto con posiciones, pero **no detecta tablas**: hay que reconstruirlas con heurísticas propias de coordenadas. | https://github.com/mozilla/pdf.js |
| 3 | **unpdf** | ~1.3k | v3.1.0 (2026-12-12) | MIT | Envoltorio moderno de PDF.js para Node 24+, Bun y serverless. Su README lo presenta como reemplazo de `pdf-parse`. Solo texto, sin tablas. | https://github.com/unjs/unpdf |
| alt. | pdf2json | ~2.2k | v4.1.1 (2026-11-06) | Apache-2.0 | Exporta texto con coordenadas a JSON. Sin tablas. | https://github.com/modesty/pdf2json |

**Conclusión 1:** para tablas, el ecosistema Python es claramente superior (Docling, OpenDataLoader, pdfplumber/camelot). La única opción Node con tablas reales es OpenDataLoader, que por debajo es Java. Sugerencia para el ADR: hacer la ingesta en Python (Docling + pdfplumber como verificación cruzada) y que produzca YAML/JSON; el resto del monorepo sigue en TS.

---

## 2. SDK de MCP en TypeScript

| # | Opción | Estrellas | Último release | Licencia | Datos clave | URL |
|---|---|---|---|---|---|---|
| 1 (recomendada) | **SDK oficial v2**: `@modelcontextprotocol/server` (+ `@modelcontextprotocol/node` / `express` / `hono` / `fastify`) | ~13.9k | server 2.6.0 (2026-12-17); node 2.1.3 | Apache-2.0 en npm. El repo está en transición MIT → Apache-2.0: el código antiguo sin consentimiento de re-licencia sigue bajo MIT | Según el README, v2 es la "stable release line" e implementa la **spec MCP 2026-07-28**. Transportes: **stdio** (`@modelcontextprotocol/server/stdio`, `StdioServerTransport`) y **Streamable HTTP** (con adaptador `@modelcontextprotocol/node` para Node http, o los de Express/Hono/Fastify). Los paquetes vienen separados (server/client/middleware). | https://github.com/modelcontextprotocol/typescript-sdk · https://ts.sdk.modelcontextprotocol.io/v2/ |
| 2 | SDK oficial v1 `@modelcontextprotocol/sdk` | (mismo repo) | 1.32.3 (2026-12-17) | MIT | Rama `v1.x`. El README dice que recibe correcciones y parches de seguridad "for at least six months after the v2 release (2026-07-27)", es decir, al menos hasta ~ene-2027. **No conviene empezar con v1.** | https://www.npmjs.com/package/@modelcontextprotocol/sdk |
| 3 | **FastMCP (TS)** `fastmcp` | ~3.3k | v4.30.37 (2026-12-16) | MIT | Framework de más alto nivel sobre el SDK (stdio + HTTP streaming). Comunitario. | https://github.com/punkpeye/fastmcp |
| 4 | Cloudflare Agents SDK (`agents`) | ~6.3k | releases continuos (2026-12-17) | MIT | Servidores MCP remotos sobre Workers/Durable Objects. Solo aplica si se despliega en Cloudflare. | https://github.com/cloudflare/agents |

---

## 3. Runtime de modelos locales en Docker

| # | Opción | Estrellas | Último release | Licencia | Imagen Docker (comprimida, amd64) | Datos clave | URL |
|---|---|---|---|---|---|---|---|
| 1 (recomendada) | **Ollama** | ~190.5k | v0.40.23 (2026-12-14) | MIT | `ollama/ollama:latest` **≈3.5 GB** (Docker Hub, 2026-12-17) | API REST con compatibilidad OpenAI. Biblioteca con tamaño y uso de memoria por etiqueta. La integran de forma nativa Open WebUI, AnythingLLM y LibreChat. La imagen pesa por las librerías GPU que trae incluidas. | https://github.com/ollama/ollama · https://hub.docker.com/r/ollama/ollama |
| 2 | **llama.cpp server** | ~139.6k | v1.2.0 (2026-12-16) | MIT | `ghcr.io/ggml-org/llama.cpp:server` **≈316 MB** | Motor sobre el que corren Ollama y otros. Servidor compatible con OpenAI. La imagen es **10 veces más liviana** que la de Ollama y encaja mejor para un paquete solo CPU. Hay que gestionar los GGUF a mano. | https://github.com/ggml-org/llama.cpp |
| 3 | **LocalAI** | ~50.9k | v5.2.0 (2026-12-05) | MIT | `localai/localai:latest` ≈311 MB (backends aparte) | API compatible con OpenAI y multi-backend (LLM, embeddings, audio). | https://github.com/mudler/LocalAI |
| ref. | vLLM | ~99k | v0.35.0 (2026-12-08) | Apache-2.0 | — | Pensado para servidores con GPU. No sirve para CPU con 8 GB. | https://github.com/vllm-project/vllm |
| ref. | RamaLama | ~3.1k | v0.26.0 (2026-11-04) | MIT | — | Ejecuta modelos en contenedores (Podman/Docker). | https://github.com/containers/ramalama |

---

## 4. Interfaz de chat con RAG + MCP (Docker)

| # | Opción | Estrellas | Último release | Licencia | Imagen (comprimida, amd64) | Soporte MCP | Datos clave | URL |
|---|---|---|---|---|---|---|---|---|
| 1 (recomendada) | **AnythingLLM** | ~69.4k | v1.21.0 (2026-12-11) | **MIT** | `mintplexlabs/anythingllm:latest` ≈1.16 GB | Sí: **stdio** (por defecto), **SSE** y **streamable**. Las herramientas MCP se usan desde los agentes (`@agent`) | Contenedor único con RAG incluido (vector DB embebido), conectores a Ollama y licencia permisiva sin cláusulas de marca. | https://github.com/Mintplex-Labs/anything-llm · https://docs.anythingllm.com/mcp-compatibility/overview |
| 2 | **Open WebUI** | ~161.4k | v0.14.2 (2026-12-18 UTC) | **"Open WebUI License"** (BSD-3 + cláusula 4 de marca; GitHub la marca NOASSERTION) | `ghcr.io/open-webui/open-webui:main` ≈1.59 GB; `:main-slim` ≈265 MB | Nativo desde v0.6.31, **solo Streamable HTTP**. stdio/SSE requieren el proxy `mcpo` | La UI más popular, con RAG integrado e integración con Ollama. **Cambio de licencia (abr-2025, ajustado el 14-abr-2026):** prohíbe quitar o alterar la marca "Open WebUI" salvo con ≤50 usuarios finales en 30 días, permiso escrito o licencia enterprise. Además exige CLA. Sirve si se conserva la marca. | https://github.com/open-webui/open-webui · https://docs.openwebui.com/features/mcp |
| 3 | **LibreChat** | ~48.3k (repo movido a `LibreChat-AI/LibreChat`) | v0.8.9 (2026-11-17, tag) | MIT | `librechat` ≈0.87–1.0 GB **más** mongo 8.0, meilisearch v1.35, pgvector y rag-api | Sí: **Streamable HTTP**, **SSE** y **stdio** (este último definido por el admin en `librechat.yaml`) | Su `docker-compose.yml` levanta 6 servicios (app, admin, MongoDB, Meilisearch, pgvector, RAG API). Demasiado pesado para un equipo con 8 GB. | https://github.com/LibreChat-AI/LibreChat · https://www.librechat.ai/docs/features/mcp |

**Conclusión 4:** para un paquete de 8 GB de RAM y distribución pública, AnythingLLM (MIT, un solo contenedor, MCP por stdio/HTTP) es la opción más simple. Open WebUI es técnicamente excelente y su imagen slim es pequeña, pero su licencia propia con cláusula de marca debe pasar por el ADR y el contradictor.

---

## 5. Modelo local por defecto

Fuente de tamaños: página `ollama.com/library/<modelo>/tags`. La columna "Size / Usage" da descarga y, en algunos casos, uso estimado de memoria. Cuantización por defecto: Q4_K_M, verificada en la página de cada etiqueta. Licencia y contexto: model card de Hugging Face.

### 5.1 Perfil CPU, equipo con 8 GB de RAM total

| # | Modelo (etiqueta Ollama) | Descarga Q4_K_M | Memoria aprox. | Licencia | Contexto | Español | URL |
|---|---|---|---|---|---|---|---|
| 1 (recomendado) | **Qwen3.5 4B** (`qwen3.5:4b`) | 3.3 GB | **4.0 GB** (Ollama "Usage") | Apache-2.0 | 262,144 nativo (Ollama: 256K) | La model card declara "201 languages and dialects". Entrada texto e imagen | https://huggingface.co/Qwen/Qwen3.5-4B · https://ollama.com/library/qwen3.5 |
| 2 | **Ministral 3 3B** (`ministral-3:3b`, instruct-2512) | 3.0 GB | ~3.5–4 GB (estimado: descarga más KV cache; Ollama no publica "Usage") | Apache-2.0 | 256K | `es` está entre los idiomas listados en la model card | https://huggingface.co/mistralai/Ministral-3-3B-Instruct-2512 · https://ollama.com/library/ministral-3 |
| 3 | **Granite 4.0 Micro** (`granite4:micro`, 3.4B) | 2.1 GB | ~2.5–3 GB (estimado) | Apache-2.0 | 128K | La model card incluye "Spanish" en Supported Languages | https://huggingface.co/ibm-granite/granite-4.0-micro · https://ollama.com/library/granite4 |
| ref. | Llama 3.2 3B (`llama3.2:3b`) | 2.0 GB | ~2.5 GB | **Llama 3.2 Community License** (no OSI, con AUP) | 128K | `es` listado | https://huggingface.co/meta-llama/Llama-3.2-3B-Instruct |
| ✗ | Gemma 4 E2B (`gemma4:e2b`) | 4.6 GB | **7.5 GB** (Ollama "Usage") | Apache-2.0 | 128K | 140+ idiomas | Demasiado para 8 GB totales. `gemma4:e2b-it-qat` pesa 4.3 GB. https://huggingface.co/google/gemma-4-E2B-it |

Nota: en un equipo de 8 GB, el SO, Docker, el chat y el MCP ocupan unos 2–3 GB. Un modelo con ~4 GB de uso entra si se limita la ventana de contexto (`num_ctx` de 4K–8K). Con 256K de contexto real la KV cache no cabe.

### 5.2 Perfil "grande", GPU de 8 GB VRAM

| # | Modelo | Descarga Q4_K_M | Memoria (Ollama "Usage") | Licencia | Contexto | URL |
|---|---|---|---|---|---|---|
| 1 | **Qwen3.5 9B** (`qwen3.5:9b`) | 6.6 GB | 7.6 GB, **justo al límite** de 8 GB (coincide con la nota de CLAUDE.md) | Apache-2.0 | 256K | https://huggingface.co/Qwen/Qwen3.5-9B |
| 2 | **Ministral 3 8B** (`ministral-3:8b`) | 6.0 GB | ~6.5–7 GB (estimado) | Apache-2.0 | 256K | https://huggingface.co/mistralai/Ministral-3-8B-Instruct-2512 |
| alt. | Gemma 4 12B (`gemma4:12b`) | 7.7 GB | 8.0 GB, no cabe completo: descarga parcial a CPU | Apache-2.0 | 256K | https://huggingface.co/google/gemma-4-12B-it |

---

## 6. Embeddings multilingües (CPU) y almacén vectorial

### 6.1 Modelos de embeddings

| # | Modelo | Parámetros / tamaño | Licencia | Contexto | Datos clave | URL |
|---|---|---|---|---|---|---|
| 1 (recomendado) | **Qwen3-Embedding-0.6B** (`qwen3-embedding:0.6b`) | 596M · 639 MB (Ollama, Q8_0) | Apache-2.0 | 32K | Multilingüe, ~4.8 M descargas/mes en HF. Corre en Ollama, así que no hace falta otro runtime. | https://huggingface.co/Qwen/Qwen3-Embedding-0.6B |
| 2 | **multilingual-e5-small** | 118M | MIT | 512 tokens | Muy liviano (~10.7 M descargas). No está en la biblioteca de Ollama: se usa con transformers.js (`@huggingface/transformers` 4.3.2) o fastembed (0.10.0). | https://huggingface.co/intfloat/multilingual-e5-small |
| 3 | **granite-embedding-278m-multilingual** (`granite-embedding:278m`) | 278M · 563 MB | Apache-2.0 | (ver card) | `es` listado explícitamente. Está en Ollama. | https://huggingface.co/ibm-granite/granite-embedding-278m-multilingual |
| ref. | bge-m3 (`bge-m3`) | 567M · 1.2 GB | MIT | 8K | Muy usado, pero más pesado. | https://huggingface.co/BAAI/bge-m3 |
| ref. | embeddinggemma-300m | 303M · 239–622 MB | **Gemma Terms** (a diferencia de Gemma 4, que es Apache) | 2K | Licencia restrictiva y contexto corto. | https://huggingface.co/google/embeddinggemma-300m |

### 6.2 Almacén vectorial ligero

| # | Opción | Estrellas | Último release | Licencia | Datos clave | URL |
|---|---|---|---|---|---|---|
| 1 (recomendada) | **LanceDB** (embebido) | ~12.1k | v0.42.1 (2026-11-30); npm `@lancedb/lancedb` 0.42.1 | Apache-2.0 | Embebido, sin servidor, basado en archivos. SDK de TS y de Python. El índice se genera en build desde `data/`. | https://github.com/lancedb/lancedb |
| 2 | **sqlite-vec** | ~8.3k | v0.1.9 (2026-03-31); último push 2026-05-18 | Apache-2.0 / MIT | Extensión de SQLite, mínima. **Sigue antes de 1.0 y sin actividad desde mayo de 2026.** | https://github.com/asg017/sqlite-vec |
| 3 | **Qdrant** (servidor) | ~36.1k | v1.20.4 (2026-12-15) | Apache-2.0 | Imagen ≈77 MB comprimida, búsqueda híbrida, muy maduro. Añade un servicio más al compose. | https://github.com/qdrant/qdrant |
| ref. | Chroma | ~29.9k | 1.5.9 (2026-05-05) | Apache-2.0 | Imagen ≈176 MB. | https://github.com/chroma-core/chroma |
| ref. | Orama | ~10.6k | v3.1.18 (2025-12-19) | Apache-2.0 (npm) | Búsqueda full-text y vectorial en JS, también en el navegador. | https://github.com/oramasearch/orama |

Nota: AnythingLLM y Open WebUI ya traen su propio almacén vectorial embebido. LanceDB o Qdrant solo hacen falta si el RAG se construye por fuera del chat, por ejemplo como herramienta MCP `buscar_articulos` semántica.

---

## 7. Cliente de la API de Claude con Message Batches (TS)

| Opción | Estrellas | Último release | Licencia | Soporte de batches | URL |
|---|---|---|---|---|---|
| **`@anthropic-ai/sdk`** (oficial) | ~2.2k | 1.22.0 (npm y GitHub `sdk-v1.22.0`, 2026-12-16) | Apache-2.0 | **Sí, confirmado en el código fuente**: `src/resources/messages/batches.ts` expone `create()` → `POST /v1/messages/batches`, además de `retrieve()`, `list()`, `delete()` (y cancel/results en el mismo recurso). Uso: `client.messages.batches.create({...})`. | https://github.com/anthropics/anthropic-sdk-typescript · https://www.npmjs.com/package/@anthropic-ai/sdk |

---

## 8. Hosting estático

| # | Opción | Uso comercial / por empresa | Ancho de banda | Builds / despliegues | Otros límites | Fuente |
|---|---|---|---|---|---|---|
| 1 (recomendada) | **Cloudflare Pages** (o Workers Static Assets) | No se encontró restricción comercial en las páginas consultadas | Workers pricing: "Requests to static assets are free and unlimited." | Free: **500 builds/mes**, 1 build concurrente, timeout de 20 min | 20,000 archivos por sitio, 25 MiB por archivo, 100 dominios por proyecto | https://developers.cloudflare.com/pages/platform/limits/ · https://developers.cloudflare.com/workers/platform/pricing/ |
| 2 | **GitHub Pages** | Restringido: *"GitHub Pages is not intended for or allowed to be used as a free web hosting service to run your online business, e-commerce site, or any other website primarily directed at either facilitating commercial transactions or providing commercial software as a service (SaaS)"*. El sitio es *"primarily as a showcase for personal and organizational projects"*. Un sitio informativo gratuito de una organización encaja; un negocio, no. | *"soft bandwidth limit of 100 GB per month"* | *"soft limit of 10 builds per hour"* (no aplica si se publica con un workflow propio de GitHub Actions); timeout de 10 min | Sitio publicado ≤1 GB | https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits · https://docs.github.com/en/site-policy/github-terms/github-terms-for-additional-products-and-features |
| 3 | **Vercel Hobby** | **No permitido para uso comercial.** Terms of Service, §4 "Hobby Plan" (Last Updated October 19, 2026): *"You shall only use the Services under a Hobby plan for your personal or non-commercial use."* | Fast Data Transfer: "First 100 GB"/mes; Fast Origin Transfer 10 GB; 1 M CDN requests | 100 despliegues/día; build de 2 vCPU y 8 GB | Si se exceden los límites puede pausar el equipo ~30 días, y la reanudación no es automática. §3: en Hobby, Vercel *"may use Your Content to train our artificial intelligence (“AI”) and machine learning models, and we may share Your Content with third parties"*. Además: *"We may shut down and terminate projects or deployments using the Hobby plan without notice for any reason or no reason."* | https://vercel.com/legal/terms (§3, §4) · https://vercel.com/docs/plans/hobby (last_updated 2026-11-12) · https://vercel.com/docs/limits/fair-use-guidelines (last_updated 2026-12-15) |

**Veredicto Vercel Hobby para Turpial Digital Labs SAS:** los términos vigentes limitan Hobby a uso "personal or non-commercial". La página actual de fair use (actualizada el 2026-12-15) **ya no trae** la definición explícita de "commercial usage" (antes decía, entre otras cosas, que contaba como comercial el trabajo de un empleado o consultor pagado). Esa definición todavía aparece en resultados de búsqueda que citan versiones anteriores de la página. Sin definición vigente, el sitio de portafolio de una sociedad comercial queda como mínimo en zona gris y muy probablemente fuera de Hobby. Se suman la cláusula de entrenamiento de IA con el contenido y el cierre sin aviso. **No usar Vercel Hobby.** Si se quiere Vercel, usar Pro (20 USD por puesto al mes, según la página de Hobby). Si no, Cloudflare Pages ($0, ancho de banda estático ilimitado, sin restricción comercial encontrada) o GitHub Pages (válido como "showcase" de un proyecto organizacional no transaccional).

---

## Riesgos y notas

1. **Licencias que no son OSI o que cambiaron en 2026:**
   - Open WebUI: licencia propia con cláusula de marca y CLA. GitHub la reporta como "NOASSERTION".
   - MinerU: cuatro cambios de licencia entre marzo y abril de 2026; hoy es Apache con atribución obligatoria.
   - PyMuPDF: AGPL, descartada.
   - Llama 3.2 y embeddinggemma: licencias propias.
   - Hay que fijar versiones y revisar `LICENSE` en cada actualización.
2. **El SDK de MCP cambió de generación:** v2 (`@modelcontextprotocol/server`, spec 2026-07-28) es la estable. Tutoriales, ejemplos y la "memoria" de los modelos suelen usar `@modelcontextprotocol/sdk` (v1), que solo tiene soporte garantizado hasta ~ene-2027. Context7 debe consultarse contra la doc `/v2/`.
3. **El repo del SDK de MCP está en transición de licencia** (MIT → Apache-2.0). No bloquea nada: ambas son permisivas.
4. **La imagen de Ollama pesa ≈3.5 GB comprimida.** Para el paquete solo CPU, el llama.cpp server (~316 MB) reduce mucho la descarga. Si se elige Ollama por comodidad, documentar el tiempo de descarga en el README del Docker.
5. **8 GB de RAM es un margen estrecho:** el modelo de ~4 GB, más el embeddings de ~0.6 GB, más el chat (~0.5–1 GB) y el SO/Docker. Hay que limitar `num_ctx`, cargar un solo modelo a la vez (`OLLAMA_MAX_LOADED_MODELS=1`) y probar en una máquina real de 8 GB antes de prometerlo.
6. **Las columnas "memoria aprox." marcadas como "estimado"** no vienen de la página de Ollama, que solo publica "Usage" para algunos modelos (qwen3.5, gemma4). Se calcularon como descarga más ~0.5–1 GB y deben medirse.
7. **Tablas de la Gaceta:** ninguna librería se probó aquí con PDF reales. Antes del ADR conviene un benchmark con 2–3 Gacetas: tablas con y sin bordes, texto a dos columnas, encabezados repetidos.
8. **OpenDataLoader requiere Java 11+** en desarrollo, CI e imagen Docker de ingesta.
9. **LibreChat cambió de organización en GitHub** (`danny-avila` → `LibreChat-AI`) y ahora publica imágenes en `registry.librechat.ai`. Por eso `releases/latest` devolvió 404 y se usó el último tag.
10. **sqlite-vec** no tiene actividad desde mayo de 2026 y sigue en 0.1.x: riesgo de mantenimiento.
11. **Vercel:** su definición pública de "commercial usage" desapareció de la página de fair use. Conviene guardar una captura (archive.org) de los términos del 2026-10-19 junto al ADR. Hobby también autoriza a Vercel a entrenar IA con el contenido desplegado.
12. **Cloudflare:** el texto oficial sobre gratuidad del tráfico estático está en la página de pricing de Workers; la página de límites de Pages no menciona el ancho de banda. Antes de decidir conviene revisar los términos de servicio de Cloudflare (no se leyeron en esta investigación).
