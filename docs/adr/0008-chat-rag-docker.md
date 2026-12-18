# ADR-0008: Chat con RAG en Docker — AnythingLLM con Ollama, embeddings multilingües y MCP propio

- **Estado:** aceptado (con medición en F7)
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-18, RF-19, RNF-11

## Contexto

`docker compose up` debe levantar cuatro piezas: el sitio, el servidor MCP (HTTP), el runtime del modelo y un chat con RAG que cite el artículo, la versión y la fuente. Todo debe caber en una máquina de 8 GB de RAM sin GPU y poder redistribuirse públicamente.

## Opciones consideradas

Datos consultados el 2026-12-17. Detalle en el inventario de datos, IA y hosting, §3, §4 y §6.

| Chat | Licencia | Imagen | MCP | Comentario |
|---|---|---|---|---|
| **AnythingLLM 1.21.0** | MIT | ≈1,16 GB, un solo contenedor con vector DB embebido | stdio, SSE, streamable | El más simple para 8 GB |
| Open WebUI 0.14.2 | "Open WebUI License": BSD-3 con cláusula de marca y CLA | `main-slim` ≈265 MB | Solo Streamable HTTP | Prohíbe quitar la marca con más de 50 usuarios; en una distribución pública de una empresa eso es un riesgo legal a evitar |
| LibreChat 0.8.9 | MIT | App de ≈1 GB más 5 servicios | Sí | Demasiado pesado para 8 GB |

| Runtime | Imagen | Comentario |
|---|---|---|
| **Ollama 0.40.23** | ≈3,5 GB (trae librerías de GPU) | Es el mismo runtime del pipeline y del perfil GPU; tiene integración nativa con AnythingLLM |
| llama.cpp server | ≈316 MB | Diez veces más liviano; los GGUF se gestionan a mano |

## Decisión

- **Chat: AnythingLLM** (MIT), conectado al MCP propio por Streamable HTTP. El espacio de trabajo viene preconfigurado con instrucciones de sistema que obligan a citar y a decir "no está en los datos".
- **Runtime: Ollama** por coherencia con el resto del proyecto. **Se mide en F7** contra llama.cpp server. Si la imagen de Ollama de 3,5 GB vuelve inviable la descarga en conexiones colombianas típicas, se adopta llama.cpp en el perfil CPU. El criterio de la medición: tiempo total de la primera descarga y memoria residente.
- **Embeddings:** según el inventario, §6:
  - opción 1: Qwen3-Embedding-0.6B;
  - opción liviana: multilingual-e5-small (MIT, 118 M parámetros).

  Almacén: el embebido de AnythingLLM (LanceDB). El índice se genera en build desde `data/` y se distribuye ya hecho, para no recalcularlo en la máquina del ciudadano.
- **Fijación:** todas las imágenes se referencian por versión exacta y digest.

## Consecuencias

- Descarga total estimada: unos 5 GB (Ollama 3,5 + AnythingLLM 1,2) más el modelo de 3,3 GB. Es mucho para datos móviles; el README del Docker lo advierte y ofrece el perfil liviano.
- AnythingLLM depende de una sola empresa (Mintplex Labs). Si cambia su licencia, la alternativa con licencia limpia es LibreChat en modo mínimo.

## Objeción del contradictor

## Respuesta
