# ADR-0008: Chat con RAG en Docker — AnythingLLM con Ollama, embeddings multilingües y MCP propio

- **Estado:** **propuesto** (chat y runtime, hasta la medición en F7) · aceptado tras objeción: compose sin telemetría, citas y aviso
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

Revisión del 2026-12-17 contra `inventario-datos-ia-hosting.md` §3, §4 y §6.

1. **El Docker del ciudadano puede rastrear y llamar a terceros.** Hay que verificar en la versión 1.21.0 si AnythingLLM trae telemetría anónima activada por defecto: su documentación la describe como desactivable con `DISABLE_TELEMETRY=true`. También puede descargar en el primer arranque su embebedor nativo o buscar actualizaciones. El principio 4 ("sin rastreo") no se limita a la web.
   - *Riesgo:* que el paquete que se publica en nombre de la empresa le envíe datos de uso a un tercero sin que el usuario lo sepa.
   - *Lo resuelve:* telemetría apagada en el compose; una prueba de humo que, después de la descarga inicial, corra con la red de salida bloqueada y registre cero conexiones salientes.

2. **El descarte de Open WebUI usa un argumento exagerado y la comparación queda sesgada.** El inventario dice "Sirve si se conserva la marca": la cláusula solo obliga si se quita la marca. Su imagen `main-slim` pesa unos 265 MB frente a 1,16 GB de AnythingLLM, es decir, unos 900 MB menos para quien descarga con datos limitados. El soporte de MCP tampoco los diferencia, porque la decisión usa Streamable HTTP, que Open WebUI sí tiene. Los argumentos en contra que sí son reales: licencia no OSI, CLA y antecedentes de cambios de licencia.
   - *Riesgo:* elegir por una razón que no se sostiene y dejar en la mesa la opción más liviana.
   - *Lo resuelve:* rehacer la comparación con criterios ponderados (licencia, peso de la imagen, memoria residente medida, citas por fuente, uso del MCP en el chat normal) y medir las dos opciones en F7. Si AnythingLLM gana, que gane con datos.

3. **El MCP solo funciona en modo agente, y las citas no son las que pide RF-19.** Según el inventario (§4), en AnythingLLM las herramientas MCP "se usan desde los agentes (`@agent`)": el chat normal hace RAG sobre su propio almacén y no llama al MCP. Llamar herramientas con un modelo de 4B en CPU tampoco es confiable. Las citas de AnythingLLM apuntan a un documento o fragmento, no a "artículo, versión y fuente", salvo que cada documento sea un artículo-versión con esos metadatos. Además no está verificado que AnythingLLM pueda importar un índice LanceDB construido aparte: su almacén depende de su base interna de espacios de trabajo y documentos y del embebedor configurado.
   - *Riesgo:* que el "índice distribuido ya hecho" no sea posible y el ciudadano espere a que se calculen los embeddings en su CPU, o que el chat cite fragmentos sin versión ni fuente.
   - *Lo resuelve:* una prueba de concepto antes de F7 que (a) importe el índice preconstruido, o documente que se calcula en el primer arranque y cuánto tarda en CPU; (b) cargue un documento por artículo-versión con un encabezado de cita; (c) verifique que la respuesta muestra artículo, versión y URL.

4. **El chat publica texto en nombre del proyecto sin las guardias del sitio.** En la web, cada pieza pasa por el auditor. En el Docker, un modelo de 4B redacta en vivo, sin lista de términos ni verificación de grounding. Preguntas como "¿esta reforma es buena?" o "¿quién votó mal?" pueden producir valoraciones que la gente le atribuirá a Turpial Digital Labs.
   - *Riesgo:* el canal con menos control rompe la neutralidad del proyecto entero.
   - *Lo resuelve:* instrucciones de sistema probadas con preguntas cargadas desde distintos lados del espectro (en el conjunto de prueba de F7, con criterios de rechazo); un aviso visible del tipo "respuesta generada en su equipo, sin las guardias del sitio"; y un filtro de términos valorativos en la salida, si la herramienta lo permite.

5. **La descarga está mal sumada.** Ollama 3,5 + AnythingLLM 1,16 + modelo 3,3 + embeddings 0,64 da unos **8,6 GB**, sin contar las imágenes web y MCP. El ADR dice "unos 5 GB más el modelo" y omite los embeddings. Además, el inventario consultó etiquetas `latest`.
   - *Riesgo:* un README que promete menos descarga de la real.
   - *Lo resuelve:* una tabla de descarga total por perfil (CPU por defecto, liviano y GPU), con llama.cpp server medido como alternativa, e imágenes fijadas por digest desde el primer compose.

## Respuesta

Se aceptan las 5 objeciones. **La elección del chat pasa a "propuesto"** hasta que haya medición.

1. **Sin rastreo.**
   - En el compose: `DISABLE_TELEMETRY=true`, o el equivalente que la documentación de la versión fijada indique (se verifica y cita al implementarlo).
   - Prueba de humo con la **red de salida bloqueada** después de la descarga inicial, con registro de cero conexiones salientes. Entra como criterio de RF-19.
2. **Comparación justa.**
   - Se reconoce: el argumento de marca contra Open WebUI estaba exagerado. La cláusula solo obliga si se quita la marca.
   - En F7 se miden **AnythingLLM y Open WebUI `main-slim`** con criterios ponderados: licencia (OSI o no, CLA), peso de la imagen, memoria residente medida, calidad de las citas y uso del MCP desde el chat normal. Gana el que tenga mejores datos.
3. **MCP y citas.** Se hace una prueba de concepto al inicio de F7, antes de construir. Debe demostrar:
   - (a) si se puede importar un índice ya calculado o, si no, cuánto tarda en CPU calcularlo en el primer arranque;
   - (b) un documento por artículo-versión con un encabezado de cita (artículo, versión, URL);
   - (c) que la respuesta muestra esos tres datos.

   Si el chat solo puede usar el MCP en modo agente, la ruta de RAG usa los documentos con cita y el MCP queda para clientes externos.
4. **Neutralidad del chat.**
   - Instrucciones de sistema probadas con el conjunto de preguntas cargadas desde distintos lados del espectro, que se crea en F3 (ADR-0005), con criterios de rechazo.
   - Aviso visible: "Respuesta generada en su equipo por un modelo local, sin las guardias del sitio. Consulte siempre el texto oficial".
   - Filtro de términos valorativos en la salida, si la herramienta lo permite.
5. **La descarga se corrige.**
   - Perfil 8 GB con Ollama: Ollama ≈3,5 + chat ≈1,2 (AnythingLLM) o ≈0,27 (Open WebUI slim) + `granite4:micro` 2,1 = **≈5,8–6,8 GB**, más web y MCP. Los embeddings e5-small pesan ≈0,1 GB y van en el MCP.
   - Con llama.cpp server (≈0,3 GB) en lugar de Ollama: **≈2,7–3,6 GB**.
   - La tabla por perfil y la elección entre Ollama y llama.cpp salen de la medición de F7. Las imágenes se fijan por digest desde el primer compose.

Estado: **propuesto** (chat y runtime, hasta la medición de F7). Lo **aceptado tras objeción**: compose sin telemetría, citas por artículo-versión y aviso de neutralidad.
