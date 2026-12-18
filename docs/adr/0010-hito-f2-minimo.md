# ADR-0010: Hito "F2-mínimo" — publicar en 48–72 h un sitio de trámite y fuentes antes de tener los 161 artículos extraídos

- **Estado:** aceptado. Responde a la objeción general 1 del contradictor
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-04, RF-09, RF-10 (solo totales), RF-16, RNF-01, RNF-02, RNF-07

## Contexto

El plan original sumaba unos 8 días de trabajo para F1 y F2, lo que llevaba la publicación hacia el 29-dic: después de las plenarias (las extraordinarias van hasta el 21-dic, Decreto 1948 de 2026, según prensa) y quizá después de la conciliación. Sin embargo, el valor del sitio es máximo **mientras se vota**. Lo más lento es extraer los 161 artículos de los PDF, y esa tarea no hace falta para explicar **en qué va** el trámite.

## Opciones consideradas

| Opción | A favor | En contra |
|---|---|---|
| **F2-mínimo con su propio gate y alcance reducido** | Sale durante las votaciones. Cada dato publicado tiene fuente | Cambia el protocolo: un gate con alcance parcial |
| Mantener F1 → F2 completo | Protocolo intacto | Sale cuando ya pasó la votación |
| Publicar sin gate | Lo más rápido | Viola los principios del proyecto |

## Decisión

Se crea el **hito F2-mínimo**, con fecha objetivo **48–72 h después del cierre de F0**. Contenido:

1. Portada con "en qué va" y el próximo paso. Si un paso no tiene fecha, se muestra con el estado "sin fecha".
2. Línea de tiempo (`data/tramite/hitos.yaml`) con `tipo_fuente` en cada hito.
3. Totales de votación, cada uno con su tipo de fuente. Cuando las fuentes no coinciden, se muestran todas (ADR-0004). Siempre con la etiqueta "voto nominal pendiente de publicación oficial".
4. Estado por artículo y corporación (ADR-0009): propio cuando exista y, si no, el de la referencia con atribución por sección. Cada artículo se identifica por número y título, con enlace al PDF oficial de la ponencia y la página (si se conoce). Todavía sin capa 4 extraída.
5. Enlaces a todos los documentos oficiales de la ficha de la Cámara: los 75 PDF, con su hash.
6. Metodología, aviso legal y "Reportar error".

**Tareas del F2-mínimo**, según la numeración del plan v2 ([`F1-F2.md`](../plan/F1-F2.md)): A.1 (monorepo), A.2 (esquemas), A.3 (entrada del pipeline), A.4 (fuentes y descarga), A.5 (hitos y totales), A.6 (estado), A.7 y A.7b (sitio y canales), A.8 (pruebas), A.9 (despliegue) y A.10 (gate).
**Tareas del hito "F2-completo":** B.1 (benchmark del motor de PDF), B.2 (extracción), B.3 (alineación), B.4 (directorio), B.5 y B.5b (fichas), B.6 (escala) y B.7 (gate).

**Gate del F2-mínimo:** se aplican los 7 pasos del protocolo **sobre ese alcance**. Los umbrales de RNF-01, RNF-02, RNF-07, RNF-10 y RNF-12 son los mismos, sin rebajas. Los requisitos que quedan por fuera se marcan ⏳ con su hito.

## Consecuencias

- Hay un sitio útil mientras se vota. Las fichas con texto oficial llegan en el F2-completo.
- El protocolo admite gates por hito, no solo por fase. Esto se registra en `CLAUDE.md`.

## Objeción del contradictor

Registrada como objeción general 1 en [`docs/gates/F0-contradictor-objeciones-generales.md`](../gates/F0-contradictor-objeciones-generales.md). Este ADR es la respuesta a esa objeción.

## Respuesta

La solución que propuso el contradictor se adopta tal cual: hito en 48–72 h, sin depender de los 161 artículos, con su propio gate de alcance reducido y registrado en un ADR de proceso. El contradictor valida esta respuesta en su veredicto del gate F0.
