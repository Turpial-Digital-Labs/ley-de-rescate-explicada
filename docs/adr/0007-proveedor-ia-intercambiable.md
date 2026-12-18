# ADR-0007: Proveedor de IA intercambiable (Ollama por defecto, Claude por API con Batches) y registro de costos

- **Estado:** aceptado
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RNF-03…RNF-06, RNF-08, RF-20

## Contexto

La IA se usa en dos lugares:
- **normalización** en la ingesta: solo donde las reglas no alcanzan;
- **generación de contenido** en F3: las capas 1–3, la explicación de los cambios entre versiones y el pase de grounding.

El anexo del autor fija Ollama local como proveedor por defecto (costo cero, ya instalado) y Claude por API como alternativa. RNF-08 exige reportar los tokens y el costo de cada ejecución.

## Opciones consideradas

| Opción | A favor | En contra |
|---|---|---|
| **Interfaz única + adaptadores (Ollama, Anthropic)** | Cambiar de proveedor es configuración; ambos admiten salida estructurada por esquema | Hay que mantener dos adaptadores |
| Solo Claude | Mayor calidad de redacción y de grounding | Cuesta dinero; depende de una clave |
| Solo Ollama | Costo cero | En la máquina del autor (RTX 3050 de 8 GB) los modelos que caben son de 4–9B: la calidad de grounding en 161 artículos está por medir |

## Decisión

1. **Interfaz única** `Proveedor.generar(system, user, esquema) -> JSON validado`. Ya existe en Python (`pipeline/pipeline/normalize/llm.py`) y se extiende para la generación de contenido. Cada llamada registra proveedor, modelo, tokens de entrada y salida, costo estimado y hash del prompt.
2. **Normalización:** Ollama por defecto, según la decisión del autor.
3. **Generación de contenido (F3):**
   - se generan los 161 artículos con los dos proveedores sobre una **muestra de 10 artículos** y se pasan por el auditor (citas, números, neutralidad, legibilidad);
   - gana el proveedor con mayor tasa de piezas aprobadas;
   - si gana Claude, se usa la API de **Message Batches**. El inventario confirma que `messages.batches` existe en `@anthropic-ai/sdk` 1.22.0; en Python, el SDK oficial `anthropic` cumple el mismo papel.
4. **Modelo de Claude:** se usa el más capaz disponible en el momento de F3 y se fija por ID exacto en la configuración. El ID y los precios se verifican en la documentación oficial cuando se implemente, no de memoria.
5. **Presupuesto:** antes de cualquier ejecución pagada se estima el costo con el conteo de tokens y se informa al autor. Una ejecución completa que supere 20 USD requiere su visto bueno.
6. La clave de la API vive solo en GitHub Secrets o en `.env` local, nunca en el repositorio.

## Consecuencias

- El costo puede ser cero (Ollama) o acotado y reportado (Claude).
- Comparar a los dos proveedores sobre una muestra agrega un día a F3, pero convierte la elección en evidencia.

## Objeción del contradictor

## Respuesta
