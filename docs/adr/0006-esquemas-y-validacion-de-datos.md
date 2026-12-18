# ADR-0006: Esquemas Zod 4 como fuente única, exportados a JSON Schema y compartidos con Python

- **Estado:** aceptado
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

## Respuesta
