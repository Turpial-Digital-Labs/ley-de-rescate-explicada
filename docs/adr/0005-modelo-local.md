# ADR-0005: Modelo local por defecto `qwen3.5:4b` (Q4_K_M) con contexto limitado; perfil grande `qwen3.5:9b`

- **Estado:** aceptado, con medición obligatoria en F7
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

## Respuesta
