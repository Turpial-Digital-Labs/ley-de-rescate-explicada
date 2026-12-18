# ADR-0001: Sitio estático con Astro + Pagefind en monorepo pnpm con TypeScript estricto

- **Estado:** aceptado tras objeción (ver Respuesta)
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

Revisión del 2026-12-17 contra `inventario-sitio-y-calidad.md`, `RF.md` y `RNF.md`.

1. **Se eligió Pagefind sin probarlo en español ni con el corpus real.** El inventario lo deja pendiente: stemming en español y peso del índice "por confirmar" (§2 y riesgo 9). Con 161 artículos × hasta 8 versiones, si se indexan todas las páginas de versión, cada búsqueda devuelve hasta 8 casi duplicados del mismo artículo y el índice crece en la misma proporción. Además RF-06 (< 200 ms) no dice si el tiempo incluye la descarga de fragmentos. En el perfil de 4G lenta de Lighthouse el RTT es de unos 150 ms, así que una sola petición de fragmento se come casi todo el presupuesto.
   - *Riesgo:* el buscador no encuentra "pensiones" cuando se busca "pensión", llena la pantalla de duplicados o incumple RF-06 por cómo está definido.
   - *Lo resuelve:* una prueba de concepto al inicio de F2 con el texto real de la ponencia que incluya (a) consultas con plurales, tildes y siglas (UVT, IVA, ACPM) con su resultado esperado; (b) una decisión documentada sobre qué versiones se indexan (`data-pagefind-ignore` o filtro por versión); (c) RF-06 reescrito para separar el tiempo de CPU del tiempo de red; (d) MiniSearch medido con los mismos datos como alternativa, no solo mencionado.

2. **El diff de texto plano deja por fuera las tablas y a quien usa lector de pantalla.** Las tarifas y los umbrales en UVT, que son el centro de una reforma tributaria, suelen ir en tablas, y un diff plano de una tabla es ilegible. Por otro lado, los lectores de pantalla más usados (NVDA, TalkBack, VoiceOver) no anuncian de forma predeterminada `<ins>` y `<del>`, ni un resaltado de color. Una persona ciega no se entera de qué cambió.
   - *Riesgo:* el comparador (RF-03) falla en los artículos que más le importan al ciudadano e incumple WCAG 1.3.1 y 1.4.1.
   - *Lo resuelve:* un criterio de aceptación en RF-03 para tablas (antes y después por celda, con las celdas cambiadas marcadas también con texto); marcado accesible con texto oculto ("agregado:", "eliminado:") o un resumen textual del cambio; una prueba E2E que lea el árbol de accesibilidad del comparador.

3. **No se evaluó la concentración de proveedor.** El ADR habla de "una sola mantenedora corporativa" sin nombrarla. Según anuncios públicos de enero de 2026 (hay que verificarlo y citarlo), la empresa detrás de Astro pasó a ser parte de Cloudflare, el mismo proveedor que el ADR-0002 recomienda para producción. Framework y hosting quedarían en la misma empresa.
   - *Riesgo:* que Astro empiece a privilegiar el runtime de Cloudflare y el artefacto deje de ser portable (RNF-14) sin que nadie lo note.
   - *Lo resuelve:* nombrar al mantenedor actual con su fuente en este ADR; una regla explícita de `output: 'static'` sin adaptador de plataforma; correr en CI, desde la primera plantilla de F2 y no solo al desplegar, la prueba de portabilidad (el mismo `dist/` servido bajo raíz y bajo subruta).

4. **Hay decisiones abiertas presentadas como tomadas, y la escala del build no está calculada.** Biome o ESLint para `.astro` e islas nativas o Preact quedan para F2, pero el plan (tarea 2.1, 1 día) no reserva tiempo para decidirlo. Tampoco se calculó el número de archivos del build: fichas × versiones × comparaciones, PNG de Open Graph y fragmentos de Pagefind, frente al límite de 20 000 archivos por sitio de Cloudflare Pages (inventario de datos, IA y hosting, §8).
   - *Riesgo:* un despliegue rechazado por el límite de archivos o un cambio de linter a mitad de F2.
   - *Lo resuelve:* en la tarea 1.1, probar Biome sobre un `.astro` real y dejar el resultado en este ADR; antes del gate F2, un build con datos sintéticos de 161 × 8 y un `check-peso` que también cuente los archivos (umbral sugerido: ≤ 15 000, para dejar margen).

## Respuesta

Se aceptan las 4 objeciones. La decisión (Astro + Pagefind) se mantiene, con estas enmiendas:

1. **Pagefind.**
   - Al inicio del hito B (tarea B.5) se hace una prueba de concepto con el texto real y el conjunto de consultas `buscador-consultas.yaml`, que incluye plurales, tildes y siglas.
   - Se indexa **solo la versión vigente** de cada artículo; las demás páginas de versión llevan `data-pagefind-ignore`.
   - MiniSearch se mide con los mismos datos. Si Pagefind no cumple, se cambia y se registra en este ADR.
   - RF-06 ya se reescribió: tiempo de CPU < 200 ms y tiempo total en 4G lenta < 1 s.
2. **Comparador accesible.** RF-03 ya se enmendó:
   - tablas comparadas celda por celda;
   - marcadores de texto ("agregado:", "eliminado:") para lectores de pantalla;
   - prueba E2E sobre el árbol de accesibilidad.
3. **Concentración de proveedor.**
   - Regla: `output: 'static'` **sin adaptador de plataforma**.
   - La prueba de portabilidad (el mismo `dist/` servido bajo raíz y bajo subruta) corre en CI desde la primera plantilla.
   - La afirmación sobre la propiedad actual de Astro se verifica y se cita en la tarea A.1. Con la regla anterior, la decisión no depende de esa respuesta.
4. **Decisiones abiertas y escala.**
   - Biome sobre un `.astro` real se prueba en A.1 y el resultado queda aquí.
   - El build sintético de 161 × 8, con conteo de archivos ≤ 15 000, es la tarea B.6.

Estado: **aceptado tras objeción**.
