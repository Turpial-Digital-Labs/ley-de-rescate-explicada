# ADR-0005: Modelo local por defecto `granite4:micro` (8 GB), `qwen3.5:4b` (16 GB) y perfil GPU `ministral-3:8b`, con embeddings fuera del runtime

- **Estado:** aceptado tras objeción, con medición obligatoria en F7 · **decisión enmendada en la Respuesta** (por defecto `granite4:micro`)
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-07, RF-19, RNF-08

## Contexto

El Docker del ciudadano debe funcionar en una máquina de **8 GB de RAM en total, sin GPU**. Ese presupuesto debe repartirse entre el sistema operativo, Docker, el chat, el MCP, el servidor web, los embeddings y el modelo. El modelo necesita:
- buen español;
- licencia abierta que permita redistribuirlo;
- capacidad de responder citando.

## Opciones consideradas

Datos de las model cards (Hugging Face) y de `ollama.com/library/<modelo>/tags`, consultados el 2026-12-17. Detalle en el inventario de datos, IA y hosting, §5.

| Modelo | Descarga Q4_K_M | Memoria | Licencia | Español |
|---|---|---|---|---|
| **Qwen3.5 4B** (`qwen3.5:4b`) | 3,3 GB | 4,0 GB (dato de Ollama) | Apache-2.0 | 201 idiomas y dialectos declarados |
| Ministral 3 3B (`ministral-3:3b`) | 3,0 GB | ~3,5–4 GB (estimado) | Apache-2.0 | `es` listado |
| Granite 4.0 Micro (`granite4:micro`) | 2,1 GB | ~2,5–3 GB (estimado) | Apache-2.0 | Spanish listado |
| Llama 3.2 3B | 2,0 GB | ~2,5 GB | Llama Community License (no OSI) | `es` listado |
| Gemma 4 E2B | 4,6 GB | 7,5 GB | Apache-2.0 | Descartado: no cabe |

Perfil grande, para GPU de 8 GB de VRAM: `qwen3.5:9b`, que ocupa 7,6 GB y queda **al límite**, o `ministral-3:8b`, con ~6,5–7 GB estimados.

## Decisión

> **Enmendada por la Respuesta (2026-12-17).** Lo vigente:
>
> - perfil 8 GB (Windows 11 + WSL2 con `memory=5GB`) → **`granite4:micro`**;
> - perfil 16 GB → `qwen3.5:4b`;
> - perfil GPU → `ministral-3:8b`;
> - embeddings con multilingual-e5-small dentro del MCP, no en Ollama;
> - umbrales: primer token ≤ 15 s y respuesta completa ≤ 60 s;
> - razonamiento desactivado, `num_ctx` sale de la medición, modelos fijados por digest;
> - el perfil se elige a mano, no de forma "automática".
>
> El texto que sigue es la propuesta original, que queda como registro.

- **Por defecto: `qwen3.5:4b`** con `num_ctx` limitado a 8192. Con 256K de contexto, la caché KV no cabe en la memoria. El RAG entrega fragmentos cortos, así que 8K bastan.
- **Plan B automático: `granite4:micro`** (unos 2 GB). El README del Docker lo indica para equipos con poca memoria libre, y un perfil del compose lo selecciona.
- **Perfil grande: `ministral-3:8b`** como opción por defecto para GPU, porque deja margen. `qwen3.5:9b` queda como alternativa documentada "al límite".
- Todas las licencias son Apache-2.0: se permite redistribuir y usar en una empresa.
- **La elección se valida en F7 midiendo**, no con lo que dicen las fichas:
  - memoria residente total del compose con `docker stats`;
  - tiempo hasta el primer token en CPU;
  - calidad en un conjunto de 30 preguntas de prueba en español sobre la reforma, con respuesta y cita esperadas.

  Si `qwen3.5:4b` hace que el compose pase de 7 GB de memoria residente, o si cita mal más que `granite4:micro`, se cambia el valor por defecto.

## Consecuencias

- La primera descarga ronda los 3,3 GB del modelo más las imágenes (ver ADR-0008). El README del Docker debe decirlo con tiempos aproximados.
- La memoria anotada como "estimada" no es evidencia: el gate de F7 exige la medición.

## Objeción del contradictor

Revisión del 2026-12-17 contra `inventario-datos-ia-hosting.md` §3–§6 y sus riesgos 4–6.

1. **La suma no cabe en 8 GB tal como está planteada.** Con los números del propio inventario: modelo 4,0 GB (dato "Usage" de Ollama, que no dice con qué contexto se midió), más embeddings Qwen3-Embedding-0.6B 0,64 GB, más AnythingLLM 0,5–1 GB, más el MCP en Node (unos 0,1–0,2 GB, estimado) y el servidor web, da **5,3–5,9 GB solo en contenedores**. Windows 11, que es el entorno de referencia del proyecto, ocupa en reposo del orden de 2,5–3,5 GB. Docker Desktop con WSL2 limita por defecto la VM al 50 % de la RAM física: **4 GB en una máquina de 8 GB**, de modo que con esa configuración el modelo de 4,0 GB no cabe ni solo. Docker Desktop en macOS también pone un tope a la memoria de su VM. Por último, el umbral de este ADR ("si el compose pasa de 7 GB residentes") dejaría 1 GB para el sistema anfitrión, lo que en Windows es imposible.
   - *Riesgo:* RF-19 incumplido justo en las máquinas de 8 GB más comunes, que corren Windows.
   - *Lo resuelve:* definir la máquina de referencia (sistema operativo, Docker Desktop o Docker Engine en Linux, límite de la VM); cambiar el umbral a "suma de contenedores ≤ límite de la VM − margen"; documentar el `memory=` de `.wslconfig` que hace falta; medir en una máquina o VM de 8 GB real; si no cabe, usar `granite4:micro` como valor por defecto en Windows.

2. **Embeddings y modelo en el mismo Ollama, con un solo modelo cargado, obligan a recargar en cada pregunta.** El inventario recomienda `OLLAMA_MAX_LOADED_MODELS=1` (riesgo 5), y el ADR-0008 calcula el embedding de la consulta con Qwen3-Embedding dentro de Ollama. Cada pregunta implicaría cargar el modelo de embeddings, descargarlo y volver a cargar 3,3 GB del modelo de chat desde el disco.
   - *Riesgo:* decenas de segundos extra por pregunta, sobre todo con discos lentos, que no aparecen en ninguna estimación.
   - *Lo resuelve:* sacar los embeddings de Ollama (por ejemplo, multilingual-e5-small, de 118 M de parámetros, en el proceso del chat o del MCP), o medir con dos modelos cargados; en cualquier caso, incluir el tiempo de recarga en la medición de F7.

3. **No hay umbral de tiempo de respuesta en CPU, y no se tuvo en cuenta el modo de razonamiento.** La familia Qwen3.x puede generar razonamiento antes de responder: en CPU son cientos de tokens que el usuario espera sin ver nada. Llenar 8K de contexto con fragmentos de RAG implica un prefill que en una CPU de gama baja puede tardar minutos antes de la primera palabra. El ADR promete medir el "tiempo hasta el primer token", pero no fija cuánto es aceptable.
   - *Riesgo:* un chat técnicamente "funcional" que nadie usa porque tarda minutos.
   - *Lo resuelve:* un umbral explícito (por ejemplo, primer token en ≤ 15 s y respuesta completa en ≤ 60 s en la máquina de referencia, con 3 fragmentos de ≤ 500 tokens); el modo de razonamiento desactivado y documentado; un `num_ctx` que salga de la medición, no fijado de antemano en 8192.

4. **El ADR se contradice y fija cosas que no son evidencia.** El título dice "perfil grande `qwen3.5:9b`", pero la decisión pone `ministral-3:8b` por defecto para GPU. Dice "Plan B automático", pero lo elige un perfil del compose, es decir, a mano. Le atribuye a Granite "unos 2 GB" cuando el inventario da 2,1 GB de descarga y unos 2,5–3 GB de memoria estimada. Las memorias de Ministral y Granite son estimaciones (nota 6 del inventario). Las etiquetas de Ollama pueden cambiar de contenido aunque conserven el nombre. Y el conjunto de 30 preguntas que decide todo todavía no existe.
   - *Riesgo:* elegir el modelo con datos que no son comparables entre sí y no poder reproducir la elección.
   - *Lo resuelve:* corregir el título o la decisión; quitar "automático" o implementar la detección de memoria; fijar los modelos por digest; crear el conjunto de 30 preguntas en F3, no en F7, equilibrado por tema, con respuesta y cita esperadas, e incluir preguntas fuera de alcance y preguntas con carga política de distintos lados para probar la neutralidad.

## Respuesta

Se aceptan las 4 objeciones. **La decisión cambia.**

1. **La memoria no cabe: el valor por defecto pasa a ser `granite4:micro`.**
   - **Máquina de referencia de RF-19:** Windows 11 con 8 GB, Docker Desktop y WSL2 con `memory=5GB` en `.wslconfig` (documentado en el README del Docker).
   - Umbral: la suma de la memoria residente de los contenedores ≤ límite de la VM − 0,5 GB.
   - Con ese presupuesto, **el perfil por defecto (8 GB) usa `granite4:micro`** (2,1 GB de descarga). `qwen3.5:4b` pasa al perfil "16 GB".
   - Se mide en F7 en una VM de Hyper-V con 8 GB, que se puede crear en el equipo del autor (64 GB).
2. **Embeddings fuera de Ollama.**
   - El embedding de la consulta se calcula **en el proceso del MCP** con multilingual-e5-small (MIT, 118 M) mediante transformers.js. Ollama queda con un solo modelo cargado, sin recargas.
   - El tiempo de recarga entra en la medición de F7 de todas formas.
3. **Umbral de latencia.**
   - En la máquina de referencia: **primer token ≤ 15 s y respuesta completa ≤ 60 s**, con 3 fragmentos de ≤ 500 tokens.
   - Modo de razonamiento desactivado y documentado.
   - `num_ctx` sale de la medición: 4096 como punto de partida.
4. **Coherencia.**
   - El título se corrige más abajo.
   - "Automático" se quita: el perfil se elige a mano, con un comando que muestra la memoria libre.
   - Las memorias "estimadas" se marcan como tales.
   - Los modelos se fijan **por digest**.
   - El conjunto de 30 preguntas se crea **en F3**, equilibrado por tema, con respuesta y cita esperadas, preguntas fuera de alcance y preguntas con carga política desde distintos lados.

**Título enmendado:** "Modelo local por defecto `granite4:micro` (8 GB), `qwen3.5:4b` (16 GB) y perfil GPU `ministral-3:8b`, con embeddings fuera del runtime".

Estado: **aceptado tras objeción**, con medición obligatoria en F7.
