# ADR-0001: Sitio estático con Astro + Pagefind en monorepo pnpm con TypeScript estricto

- **Estado:** aceptado
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-01…RF-06, RF-13, RF-14, RF-17, RF-22, RNF-01, RNF-02, RNF-07, RNF-09, RNF-11, RNF-14

## Contexto

El sitio debe cargar rápido en un móvil de gama baja con 4G lenta (Lighthouse ≥ 95, ≤ 100 KB de JS por página), funcionar sin servidor ni terceros, tener búsqueda de texto completo y desplegarse igual en varios hostings estáticos. Hay muchas páginas de contenido (161 artículos × 7 versiones) y poca interacción: filtros, buscador, selector de versión y simuladores.

## Opciones consideradas

Los datos están en [`docs/dependencias/inventario-sitio-y-calidad.md`](../dependencias/inventario-sitio-y-calidad.md) (§1, §2 y §12), consultados el 2026-12-17.

| Opción | A favor | En contra |
|---|---|---|
| **Astro 7.5.2** | Islas nativas con 0 KB de JS por defecto; colecciones de contenido tipadas con Zod; MIT; 64,7 k ★; 14 M descargas/sem; release del 2026-12-15 | Las versiones mayores cambian a menudo (hay que fijar la versión y migrar con plan) |
| Eleventy 3.1.8 | Muy simple; HTML puro | Sin islas propias; integración con TS menos fluida |
| SvelteKit 3.5.3 + adapter-static | Muy activo | Hidrata la página completa: más JS en gama baja |

Buscador: **Pagefind 1.6.0** (índice fragmentado que se descarga bajo demanda, sin servidor) frente a MiniSearch 7.2.0 y FlexSearch 0.8.x, que obligan a descargar el índice completo.

## Decisión

- Monorepo con **pnpm workspaces**: `apps/web` (Astro), `packages/datos` (esquemas y carga de `data/`), `packages/mcp` (F6) y `pipeline/` (Python, ver ADR-0003). Versiones fijadas con lockfile y con `packageManager`/`engines` en `package.json`.
- **Astro 7.5.x** con islas solo donde hay interacción. Sin frameworks de UI pesados: las islas se escriben en componentes nativos o en Preact (se decide en F2 midiendo el peso).
- **Pagefind 1.6.x** para la búsqueda.
- TypeScript con `strict`, `noUncheckedIndexedAccess` y `exactOptionalPropertyTypes`.
- Herramientas de calidad (§6–§12 del inventario):
  - pruebas unitarias con Vitest 5.1 y cobertura v8;
  - pruebas E2E con Playwright 1.66 y @axe-core/playwright 4.14;
  - Lighthouse con @lhci/cli 0.18, guardando los informes en `filesystem`;
  - markdownlint-cli2 para la documentación y lychee para los enlaces;
  - Biome 2.6 para lint y formato. Si no soporta bien los archivos `.astro`, se usa ESLint con el plugin de Astro y se registra en este ADR.
- Diff con `diff` (jsdiff) 9.0, imágenes Open Graph con @resvg/resvg-js 2.6.2 (ver ADR-0006 para los esquemas).
- Sin fuentes tipográficas externas: se usa la pila de fuentes del sistema o una fuente autoalojada en subset (RNF-07).

## Consecuencias

- Cumplir RNF-01 depende de la disciplina con las islas: el verificador mide el JS por página en cada gate.
- Astro tiene una sola mantenedora corporativa: si el proyecto cambia de rumbo, el contenido sigue en `data/` y en Markdown, y las páginas son HTML estático que se puede migrar.
- Una actualización mayor de Astro solo se hace por ADR.
- La comparación de versiones queda acotada al diff de texto plano.

## Objeción del contradictor

## Respuesta
