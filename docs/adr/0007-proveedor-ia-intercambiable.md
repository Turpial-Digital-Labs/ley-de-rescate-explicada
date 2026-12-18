# ADR-0007: Proveedor de IA intercambiable (Ollama por defecto, Claude por API con Batches) y registro de costos

- **Estado:** aceptado tras objeción (ver Respuesta)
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

> **Enmendada por la Respuesta (2026-12-17).** El punto 3 queda así: se genera una muestra estratificada de **≥ 30 piezas** con ambos proveedores. El juez de grounding es de otra familia que el generador, y el auditor se calibra con un conjunto de oro. El modo (lotes o llamadas síncronas) se decide según la fecha objetivo. El punto 5 queda así: el tope de 20 USD se reemplaza por "la estimación con tokens reales (después de B.2) + 30 %, aprobada por el autor". `generado_con` guarda el digest, el runtime y los parámetros de muestreo. El reporte del auditor incluye una métrica de simetría.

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

Revisión del 2026-12-17. La decisión del autor (Ollama por defecto y Claude como alternativa) no se reabre; se objeta cómo se elige y se mide.

1. **Diez artículos y un juez que no es independiente no deciden nada.** El texto además se contradice: "se generan los 161 artículos con los dos proveedores sobre una muestra de 10". Con 10 piezas, un 7/10 frente a un 9/10 no se distingue del ruido. Y el auditor verifica el grounding con un "segundo pase del modelo": si ese juez es el mismo modelo que generó, o uno de la misma familia, tiende a aprobarse a sí mismo.
   - *Riesgo:* elegir el proveedor por azar y después publicar sin revisión humana, confiando en un auditor que nadie calibró.
   - *Lo resuelve:* una muestra estratificada de ≥ 30 piezas (artículos largos, con tablas, con números, de varios temas); un juez distinto del generador; y un conjunto de oro etiquetado una sola vez por una persona para **calibrar al auditor**. Esto no es revisión previa de las piezas, así que no contradice el principio 3. Reportar la tasa de aprobación y también la de falsos aprobados del auditor.

2. **Message Batches y la urgencia van en direcciones opuestas, y el costo no se ha estimado.** Los lotes procesan dentro de una ventana de hasta 24 horas (la mayoría antes, según la documentación, que hay que citar). El valor del sitio es máximo mientras se vota, hasta el 21-dic, y luego en la conciliación. El tope de 20 USD no tiene ninguna estimación que lo respalde, aunque ya se puede calcular: unas 6 piezas por artículo, una explicación por cada par de versiones y el pase de grounding.
   - *Riesgo:* que el contenido llegue tarde por ahorrar, o que el tope bloquee la ejecución el día en que más se necesita.
   - *Lo resuelve:* una estimación en USD con conteo real de tokens apenas termine la tarea 1.6; decidir entre lotes y llamadas síncronas según la fecha objetivo de publicación; justificar el tope con esa estimación.

3. **`prompt_hash` no basta para reproducir una pieza.** Las etiquetas de Ollama (`qwen3.5:9b`) pueden volver a publicarse con otro contenido, y la salida depende también de la versión del runtime, la temperatura, la semilla y la cuantización.
   - *Riesgo:* no poder explicar por qué una pieza publicada dice lo que dice cuando alguien la reporta.
   - *Lo resuelve:* que `generado_con` guarde `modelo_digest`, `runtime` y su versión, los parámetros de muestreo y la semilla.

4. **La lista de términos detecta palabras, no encuadres.** Dos proveedores pueden diferir en cómo encuadran sin usar ninguna palabra prohibida: qué efecto mencionan primero, qué perfiles marcan como afectados o si describen las alzas con más detalle que las bajas.
   - *Riesgo:* un sesgo sistemático que pasa todas las guardias.
   - *Lo resuelve:* una métrica de simetría en el reporte del auditor: distribución de `tipo_impacto` por tema y redacción paralela para alzas y bajas ("sube de X a Y" / "baja de X a Y"); prompts con estructura fija; y, en el conjunto de prueba, pares de artículos de signo opuesto.

## Respuesta

Se aceptan las 4 objeciones. Enmiendas al punto 3 de la decisión, cuyo texto contradictorio se corrige así: "se genera una **muestra** con los dos proveedores".

1. **Muestra y juez.**
   - La muestra es estratificada, de **≥ 30 piezas**: artículos largos, con tablas, con números y de varios temas.
   - El juez de grounding es **de otra familia** que el generador.
   - Un **conjunto de oro** de 30 piezas, etiquetado una sola vez por una persona, sirve para calibrar al auditor. Se reporta su tasa de falsos aprobados. No es revisión previa de lo publicado, así que no contradice el principio 3. Necesita unas horas de una persona (el autor o alguien que él designe): queda como dependencia de F3.
2. **Lotes frente a urgencia.**
   - El costo en USD se estima con conteo real de tokens apenas exista el articulado (tarea B.2).
   - El modo (Message Batches o llamadas síncronas) se decide según la fecha objetivo de publicación de F3.
   - El tope de 20 USD se reemplaza por "la estimación + 30 %, aprobada por el autor".
3. **Reproducibilidad.** `generado_con` guarda `proveedor`, `modelo` y `modelo_digest` (o el ID exacto en la API), `runtime` y su versión, `temperatura`, `semilla` y `prompt_hash`.
4. **Encuadre.**
   - Prompts con estructura fija y redacción paralela: "sube de X a Y" / "baja de X a Y".
   - El reporte del auditor incluye una **métrica de simetría**: la distribución de `tipo_impacto` por tema y la longitud de la explicación de alzas frente a bajas.
   - El conjunto de prueba incluye pares de artículos de signo opuesto.

Estado: **aceptado tras objeción**.
