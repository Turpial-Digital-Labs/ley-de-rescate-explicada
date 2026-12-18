# ADR-0006: Esquemas Zod 4 como fuente única, exportados a JSON Schema y compartidos con Python

- **Estado:** aceptado tras objeción (ver Respuesta)
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-17, RNF-05, RNF-10, RNF-12

## Contexto

Cuatro consumidores leen los mismos datos:
- el sitio (TypeScript);
- el pipeline (Python, con modelos Pydantic en `pipeline/pipeline/models.py`);
- el servidor MCP;
- la API pública, que necesita esquemas publicados.

Si cada uno define su propio esquema, los esquemas divergen y el principio de "una sola redacción" se rompe.

## Opciones consideradas

Datos en [`inventario-sitio-y-calidad.md`](../dependencias/inventario-sitio-y-calidad.md) §4.

| Opción | A favor | En contra |
|---|---|---|
| **Zod 4.6.7 + `z.toJSONSchema()` + Ajv 8.20 en CI** | Exportación nativa a JSON Schema (verificado en 4.6.7); base de las colecciones de Astro; 44,6 k ★ | Zod es TS: Python lo consume solo a través del JSON Schema exportado |
| JSON Schema escrito a mano como fuente + tipos generados | Neutral respecto al lenguaje | Escribir JSON Schema a mano es propenso a errores y verboso |
| Pydantic como fuente (exporta JSON Schema) | Ya existe en el pipeline | El sitio y el MCP quedarían dependiendo de un paso de Python para tener sus tipos |

## Decisión

1. **Fuente única:** los esquemas Zod en `packages/datos/src/esquemas/` (un archivo por entidad: articulo, version, hito, votacion, congresista, perfil, tema, glosario, posicion, proyecto).
2. `pnpm esquemas` exporta `schema/*.schema.json` (JSON Schema 2020-12). Estos archivos se versionan y se publican en `/api/v1/schema/`.
3. CI: un script propio con **Ajv 8.20** (`ajv-cli` está abandonado) valida todo `data/**/*.{yaml,json}` y el `/api` generado.
4. **Python:** el pipeline valida su salida contra los mismos `schema/*.schema.json` antes de escribir en `data/` (con la librería `jsonschema`). Los modelos Pydantic del pipeline quedan como modelos internos de trabajo (documentos crudos, staging). Una prueba de contrato verifica que lo que el pipeline escribe en `data/` valida contra el esquema publicado.
5. Todo campo factual lleva el bloque `fuente: {url, documento, ubicacion, fecha_consulta, metodo, oficial, hash?}`, donde `metodo` toma uno de estos valores: `scraping`, `api`, `captura_manual`, `derecho_peticion` (según FUENTES-DE-DATOS §3).

## Consecuencias

- Agregar un campo exige cambiar el esquema Zod, regenerar el JSON Schema y, si el pipeline lo produce, ajustar Python. La prueba de contrato detecta el olvido.
- `fuente.oficial: false` permite integrar la referencia de terceros sin mezclarla con lo oficial (ADR-0009).

## Objeción del contradictor

Revisión del 2026-12-17 contra `pipeline/pipeline/models.py`, `pipeline/pipeline/sources/referencia.py` y `RF.md`.

1. **Ya hay dos vocabularios y no coinciden.** El ADR da por hecho que la prueba de contrato detecta las divergencias, pero esa prueba no existe, y las diferencias ya están ahí:

   | Concepto | Pipeline (`models.py`) | ADR-0006 / RF |
   |---|---|---|
   | Hash del archivo | `sha256` | `hash` |
   | `metodo` | incluye `llm_normalizacion` | no está en el enum |
   | Estados | `aprobado_con_modificaciones`, `por_verificar`; no tiene `nuevo` ni `conciliado` | `aprobado-con-modificaciones`, `nuevo`, `conciliado`; no tiene `por_verificar` |
   | IDs de versión | `ponencia_1`, `aprobado_1`, `ponencia_2` | `primer-debate`, `ponencia-2d-camara`… |

   - *Riesgo:* la primera corrida real escribe en `data/` valores que el sitio rechaza o, peor, que interpreta mal.
   - *Lo resuelve:* una tabla de correspondencia y un vocabulario único decididos antes de la tarea 1.2, y la prueba de contrato como primera prueba de F1 (TDD).

2. **`oficial: bool = True` por defecto es inseguro, y un booleano no alcanza.** En `models.py`, a cualquier dato al que se le olvide marcar la procedencia se le publica como oficial. Además, el ADR-0004 muestra que hacen falta más niveles que "oficial / no oficial": acta o registro, comunicado institucional, transmisión, derecho de petición, terceros y prensa.
   - *Riesgo:* un dato de prensa o de terceros que aparece como oficial por omisión. Es la falla de neutralidad más difícil de detectar.
   - *Lo resuelve:* un campo obligatorio, sin valor por defecto, `tipo_fuente` (enum: `documento_oficial`, `comunicado_oficial`, `transmision_oficial`, `derecho_peticion`, `tercero`, `prensa`), del que se deriva `oficial`; y una prueba que falle si el campo falta.

3. **Zod → JSON Schema pierde reglas, y Python validaría contra un esquema más débil.** `z.toJSONSchema()` no puede representar `.refine()`, `.superRefine()` ni `.transform()`. Las reglas de negocio de RF-04 ("todo estado distinto de pendiente tiene fuente") y de RF-10 ("nominal es null o está completo"; "la suma de nominales cuadra") se escribirían justamente así.
   - *Riesgo:* datos que pasan la validación en Python y fallan en TypeScript, o reglas que solo se cumplen en un lado.
   - *Lo resuelve:* una regla de diseño. Las invariantes de una sola entidad se expresan con construcciones que JSON Schema sí tiene (`required`, `if`/`then`, `enum`). Las invariantes entre entidades van en scripts `check-*` que corren sobre `data/` sin importar el lenguaje. Además, un juego de fixtures válidos e inválidos que se pasa por Zod, por Ajv y por `jsonschema` de Python, con el mismo resultado esperado en los tres.

4. **Repetir el bloque `fuente` en cada campo no escala.** "Todo campo factual lleva el bloque fuente" multiplicado por 161 artículos, 8 versiones, varias capas y dos corporaciones produce YAML enorme y una `/api` pesada para un móvil o para el contexto de un cliente MCP.
   - *Riesgo:* archivos imposibles de revisar en un PR e incumplir el presupuesto de peso.
   - *Lo resuelve:* fuentes normalizadas en `data/fuentes/` con un ID, y campos que solo guardan `fuente_id` (más la ubicación exacta: página o párrafo); medir el tamaño del JSON de una ficha en `/api` y fijarle un umbral.

## Respuesta

Se aceptan las 4 objeciones. Enmiendas a la decisión:

1. **Un solo vocabulario.**
   - La tabla de correspondencia entre el pipeline y los esquemas es la primera entrega de la tarea A.2. Los valores canónicos se escriben en `snake_case`, porque así ya los usan los datos del pipeline.
   - Los IDs de versión se fijan con los documentos reales en A.4.
   - La **prueba de contrato es la primera prueba de F1** (TDD).
2. **`tipo_fuente` obligatorio, sin valor por defecto.**
   - Valores: `documento_oficial`, `derecho_peticion`, `transmision_oficial`, `comunicado_oficial`, `tercero`, `prensa`.
   - `oficial` se deriva de él.
   - En A.3 se elimina el `oficial: bool = True` de `models.py`, con una prueba que falla si el campo falta.
3. **Las invariantes no se pierden en JSON Schema.** Regla de diseño:
   - las invariantes de una sola entidad se escriben solo con construcciones que JSON Schema representa (`required`, `enum`, `if`/`then`); `.refine()` y `.transform()` quedan prohibidos en los esquemas exportables;
   - las invariantes entre entidades van en scripts `check-*` que corren sobre `data/`;
   - un juego de fixtures válidos e inválidos pasa por Zod, Ajv y `jsonschema` de Python, con el mismo resultado esperado en los tres.
4. **Fuentes normalizadas.**
   - `data/fuentes/<id>.yaml` guarda URL, documento, tipo, licencia, hash y fecha de consulta.
   - Los campos guardan `fuente_id` y la `ubicacion` exacta (página o párrafo).
   - Umbral: el JSON de una ficha en `/api` pesa ≤ 50 KB gzip, medido en B.5.

Estado: **aceptado tras objeción**.
