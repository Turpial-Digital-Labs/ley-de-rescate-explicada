# Inventario de dependencias: sitio y calidad

> Investigación de solo lectura. No se instaló nada en el proyecto. Todos los datos se consultaron el **2026-12-17** con:
> `gh api repos/OWNER/REPO` (estrellas, `pushed_at`, licencia, archivado), `gh api repos/OWNER/REPO/releases/latest`,
> `gh api repos/OWNER/REPO/commits?per_page=1` (último commit en la rama por defecto),
> `npm view PAQUETE version time.modified license engines type exports --json` y
> `https://api.npmjs.org/downloads/point/last-week/PAQUETE` (semana **2026-12-10 a 2026-12-16**).
> Entorno local de consulta: Node v24.21.0, npm 11.19.0, gh 2.102.0. Última versión de pnpm en npm: 12.29.0.

**Cómo leer las tablas**

- Las fechas están en UTC (AAAA-MM-DD). En Colombia (UTC−5), una fecha "2026-12-18" con hora anterior a las 05:00 UTC sigue siendo el 17-dic.
- "Release GH" es lo que devuelve `releases/latest`. En los monorepos ese release puede ser de otro paquete del mismo repo. Por eso también se muestra la versión npm y su `time.modified`: la última modificación del registro, que suele coincidir con la última publicación de cualquier etiqueta (incluidas alpha y beta).
- "Node 24 / ESM / pnpm" se basa en el campo `engines` y en `type`/`exports` de npm. "Sin engines" quiere decir que el paquete no declara restricción. "Script de instalación" quiere decir que pnpm (que desde la v10 bloquea por defecto los scripts de instalación de las dependencias) exige autorizarlo de forma explícita (`allowBuilds`/`onlyBuiltDependencies`).
- Ningún paquete consultado tiene la marca `deprecated` en npm.

---

## 1. Generador de sitio estático con islas

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `astro` / withastro/astro | 64 671 | @astrojs/vercel@12.0.2, 2026-12-15 (monorepo) | 7.5.2 (2026-12-15) | 2026-12-18 | MIT en npm (GH: NOASSERTION por avisos de terceros en LICENSE) | 14 184 336 | engines `node >=22.23.4`, `pnpm >=7.1.0`: OK / ESM puro / OK, pnpm declarado | Las islas son nativas y el JS es cero por defecto, lo que cumple RNF-01 (≤ 100 KB JS). Tiene colecciones de contenido tipadas con Zod. Es el ecosistema más grande y el más activo. |
| 2 | `@11ty/eleventy` / 11ty/eleventy | 20 090 | v3.1.8, 2026-11-03 | 3.1.8 (2026-12-11) | 2026-12-17 | MIT | 366 426 | `node >=18`: OK / ESM / OK | Es más simple y genera HTML puro. No trae islas propias: hay que montarlas a mano (por ejemplo con el componente `<is-land>` del mismo equipo). Los datos se pueden tipar, pero la integración con TS no es tan fluida como en Astro. |
| 3 | `@sveltejs/kit` + `@sveltejs/adapter-static` / sveltejs/kit | 20 953 | @sveltejs/kit@3.5.3, 2026-12-14 | kit 3.5.3 (2026-12-14); adapter-static 4.0.1 (2026-11-05) | 2026-12-18 | MIT | 5 447 417 (kit); 1 957 442 (adapter) | `node >=22.17`: OK / ESM / OK | Es un framework de aplicación. El prerenderizado completo funciona, pero por defecto hidrata la página entera: no hay islas parciales y en gama baja carga más JS que Astro. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 2. Buscador estático sin servidor (índice en build)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `pagefind` / Pagefind/pagefind | 5 628 | v1.6.0, 2026-11-01 | 1.6.0 (2026-11-01) | 2026-11-26 | MIT | 4 862 507 | sin engines; binario Rust repartido en dependencias opcionales por plataforma (sin script de instalación): OK / ESM / OK | Indexa el HTML ya construido y parte el índice en fragmentos que se descargan bajo demanda, así que el cliente baja pocos KB por búsqueda: ideal para móvil de gama baja. Funciona sin servidor ni terceros. El soporte de stemming en español está por confirmar en su documentación (ver Riesgos, punto 9). |
| 2 | `minisearch` / lucaong/minisearch | 6 238 | sin releases GH | 7.2.0 (2025-09-16) | 2025-09-16 | MIT | 7 729 881 | sin engines / ESM / OK | Es maduro y pequeño. El índice se serializa en build, pero el cliente descarga el índice completo de una vez (escala peor con muchos artículos) y el stemming en español corre por nuestra cuenta. Lleva unos 15 meses sin commits: estable, pero quieto. |
| 3 | `flexsearch` / nextapps-de/flexsearch | 13 821 | 0.8.2, 2025-05-21 | 0.8.212 (2025-09-06) | 2026-05-29 | Apache-2.0 | 1 513 574 | sin engines / tiene `exports` / OK | Es muy rápido, pero la API cambió mucho entre la 0.7 y la 0.8 y la 0.8.x sigue siendo pre-1.0. El índice también se descarga completo y la integración con el HTML generado es manual. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 3. Diff de texto (palabra / frase)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `diff` (jsdiff) / kpdecker/jsdiff | 9 235 | sin releases GH (publica solo en npm) | 9.0.0 (2026-04-13) | 2026-12-15 | BSD-3-Clause | 218 839 937 | `node >=0.3.1`: OK / ESM (`type: module` + `exports`) / OK | Trae funciones nativas por palabra (`diffWords`, `diffWordsWithSpace`) y por oración (`diffSentences`), justo la granularidad que se necesita para comparar versiones de artículos. Tiene tipos, está muy probado y sigue activo. |
| 2 | `@sanity/diff-match-patch` / (fork de google/diff-match-patch) | 8 131 (repo original de Google) | — | 3.2.1 (2026-09-21) | original: 2019-07-25 (**archivado**) | Apache-2.0 | 2 408 885 | `node >=18.18`: OK / ESM / OK | Es un fork mantenido, en TS y ESM, del algoritmo de Myers de Google. Trabaja por caracteres con limpieza semántica, así que para lograr diff por palabra hay que tokenizar antes. Conviene si algún día se necesita patch/match. |
| 3 | `fast-diff` / jhchen/fast-diff | 712 | sin releases GH | 1.3.0 (2023-06-09) | 2023-05-19 | Apache-2.0 | 47 467 758 | sin engines / CJS sin `exports` / OK | Es una versión reducida de diff-match-patch, solo por caracteres. Lleva más de 3 años sin actividad: es la última opción. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

> El paquete npm `diff-match-patch` (JackuB/diff-match-patch, 268 ★, v1.0.5, última modificación 2022-06-15, último commit 2022-12-07) y el repo `google/diff-match-patch` (**archivado**) se descartan por abandono.

## 4. Validación de datos tipada con exportación a JSON Schema + validador para CI

### 4a. Esquemas tipados

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `zod` / colinhacks/zod | 44 584 | v4.6.7, 2026-10-12 | 4.6.7 (2026-12-12) | 2026-12-15 | MIT | 516 091 698 | sin engines / ESM + CJS (`exports`) / OK | La v4 exporta JSON Schema de forma nativa con `z.toJSONSchema()`: verificado, el módulo `v4/core/to-json-schema.js` existe en 4.6.7. Las colecciones de Astro lo usan como base, así que el sitio y el CI comparten un único esquema. **No hace falta** `zod-to-json-schema` (3.25.2, ISC), que era para Zod 3. |
| 2 | `valibot` + `@valibot/to-json-schema` / open-circle/valibot | 9 172 | v1.6.0, 2026-12-04 | 1.6.0 (2026-12-04); to-json-schema 1.8.1 | 2026-12-15 | MIT | 41 148 061; 11 118 385 | sin engines / ESM / OK | Es modular y su bundle es mínimo: tiene la ventaja si se valida en el navegador. La exportación a JSON Schema viene en un paquete aparte. Se integra menos directamente con Astro. |
| 3 | `typebox` / sinclairzx81/typebox | 7 049 | sin releases GH | 1.4.10 (2026-12-17) | 2026-12-17 | MIT en npm (GH: NOASSERTION) | 19 198 811 (`@sinclair/typebox` 0.34.52 heredado: 180 776 334) | sin engines / ESM / OK | El tipo es JSON Schema por diseño (no requiere conversión). Ojo: el paquete cambió de nombre de `@sinclair/typebox` (0.34) a `typebox` (1.x). La API es más verbosa para datos editoriales. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

### 4b. Validador JSON Schema para CI (validar YAML/JSON de `data/`)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `ajv` (+ `ajv-formats`) / ajv-validator/ajv | 14 903 | v8.20.0, 2026-04-24 | 8.20.0 (2026-04-24); ajv-formats 3.0.1 (2024-03-30) | 2026-04-24 | MIT | 583 243 946; 236 695 643 | sin engines / CJS (se puede importar desde ESM) / OK | Es el estándar de facto: soporta draft 2020-12 (`ajv/dist/2020`), compila los esquemas y da errores detallados. Recomendado con un script TS propio (unas 30 líneas), **no** con `ajv-cli` (ver la nota). |
| 2 | `@hyperjump/json-schema` / hyperjump-io/json-schema | 326 | v1.18.2, 2026-12-08 | 1.18.1 (2026-12-08) | 2026-12-17 | MIT | 508 118 | sin engines / ESM / OK | Es el que más se ciñe a la especificación (2020-12 y siguientes) y está muy activo. Más lento y con menos ecosistema que Ajv. |
| 3 | `@cfworker/json-schema` / cfworker/cfworker | 711 | (monorepo) @cfworker/uuid@4.0.7, 2026-12-17 | 4.1.9 (2026-12-17) | 2026-12-17 | MIT | 20 997 493 | sin engines / ESM / OK | Es liviano, sin `eval`/`new Function`, y sirve también en el navegador o en edge. Da menos detalle en los errores. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

> `ajv-cli` (ajv-validator/ajv-cli, 318 ★): último release v5.0.0 del 2021-03-28, último commit 2021-08-01, última modificación en npm 2023-04-28. Está **abandonado en la práctica**.

## 5. Renderizado SVG→PNG en build (tarjetas Open Graph)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `@resvg/resvg-js` / thx/resvg-js | 2 022 | v2.6.2, 2024-03-26 | 2.6.2 (2026-01-28); `next` = 2.7.0-alpha.2 | 2026-03-26 | MPL-2.0 | 9 751 699 | `node >= 10`: OK / CJS con binarios napi precompilados (sin script de instalación) / OK | Fidelidad SVG alta y determinista, con fuentes locales cargables y sin dependencias del sistema. Es la pareja habitual de `satori` (ver la nota). **Ojo:** la versión estable tiene más de 2 años; está mantenido, pero a ritmo lento. Variante `@resvg/resvg-wasm` (misma versión y licencia, 8 452 704/sem) si fallaran los binarios. |
| 2 | `sharp` / lovell/sharp | 32 929 | v0.35.6, 2026-11-28 | 0.35.6 (2026-11-28) | 2026-12-07 | Apache-2.0 | 189 318 294 | `node >=20.9.0`: OK / CJS + `exports` / OK; binarios precompilados por dependencias opcionales, sin postinstall | Muy activo y ya lo usa Astro para imágenes. Rasteriza SVG con librsvg, que es menos fiel que resvg con texto y fuentes personalizadas. Buena opción si se quiere una sola dependencia de imágenes. |
| 3 | `canvas` (node-canvas) / Automattic/node-canvas | 10 710 | v3.2.5, 2026-12-10 | 3.2.5 (2026-12-10) | 2026-12-15 | MIT en npm (GH no detecta licencia) | 12 353 075 | `node ^18.12.0 \|\| >= 20.9.0`: OK / CJS / **tiene script de instalación** (`prebuild-install \|\| node-gyp rebuild`) | Dibuja de forma imperativa, no convierte SVG de manera directa. Depende de Cairo nativo y puede compilar si no hay binario precompilado: es la opción más frágil en Windows y CI. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

> Complemento (no es alternativa): `satori` (vercel/satori, 14 300 ★, release 0.67.0 del 2026-12-17, MPL-2.0, ESM, `node >=16`, 9 299 109/sem) convierte JSX/HTML+CSS en SVG. La cadena típica es satori → SVG → resvg → PNG. Si las plantillas SVG tipadas se escriben a mano (sección 8 del prompt maestro), no hace falta.

## 6. Pruebas unitarias con cobertura

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `vitest` + `@vitest/coverage-v8` / vitest-dev/vitest | 17 628 | v5.1.2, 2026-11-25 | 5.1.2 (2026-12-16) | 2026-12-17 | MIT | 211 095 702; 73 141 751 | `node ^22.12.0 \|\| ^24.0.0 \|\| >=26.0.0`: OK / ESM / OK, soporte de workspaces | TS y ESM sin configuración. Astro lo integra (`getViteConfig`). La cobertura V8 permite umbrales por carpeta, útil para el ≥ 90 % en lógica de RNF-09. |
| 2 | `node:test` (integrado) + `c8` / nodejs/node + bcoe/c8 | 122 570 (node); 2 130 (c8) | Node v27.0.0-alpha (2026-12-17); c8 v12.0.0, 2026-07-14 | c8 12.0.0 (2026-07-16) | node 2026-12-18; c8 2026-07-14 | MIT (Node, GH: NOASSERTION); ISC (c8) | c8: 5 587 310 | Node 24 trae runner y `--experimental-test-coverage`; c8 `>=23`: OK / ESM / OK | Cero dependencias de runner. Menos ergonomía (mocks, snapshots, reporters) y TS depende del type stripping de Node 24. |
| 3 | `jest` / jestjs/jest | 45 461 | v30.5.2, 2026-09-18 | 30.5.2 (2026-09-18) | 2026-12-10 | MIT | 65 666 153 | `node ... >=24.0.0`: OK / ESM todavía con fricción (VM modules) / OK | Maduro, pero ESM y TS requieren transformadores y configuración extra. En un monorepo ESM con Vite pierde frente a Vitest. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 7. Pruebas E2E con inspección de red (0 peticiones a terceros)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `@playwright/test` / microsoft/playwright | 102 777 | v1.66.1, 2026-12-18 00:10 UTC (17-dic en Colombia) | 1.66.1 (2026-12-18) | 2026-12-17 | Apache-2.0 | 140 663 154 | `node >=20`: OK / `exports` / OK; los navegadores se descargan con `playwright install` (no en postinstall) | `page.on('request')` y `context.route('**/*')` permiten afirmar que todo host es el propio, con Chromium, Firefox y WebKit. Emulación de móvil y red lenta. Integración directa con `@axe-core/playwright`. |
| 2 | `puppeteer` / puppeteer/puppeteer | 95 962 | puppeteer-core-v26.3.0, 2026-12-17 | 26.3.0 (2026-12-17) | 2026-12-17 | Apache-2.0 | 16 233 191 | `node >=22.12.0`: OK / ESM / **script de instalación** (`node install.mjs` descarga Chrome) | Intercepción de red completa vía CDP. Sin runner propio y con menos navegadores (Chrome y Firefox). |
| 3 | `cypress` / cypress-io/cypress | 51 072 | v16.6.0, 2026-12-15 | 16.6.0 (2026-12-15) | 2026-12-17 | MIT | 7 928 173 | `node ^22 \|\| ^24 \|\| >=26`: OK / `exports` / **script de instalación** (descarga un binario de unos 500 MB) | `cy.intercept` sirve, pero el binario Electron es pesado, el paralelismo y los dashboards son de pago (Cypress Cloud) y su modelo de ejecución dentro del navegador hace más difícil auditar todas las peticiones. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 8. Lighthouse CI

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `@lhci/cli` / GoogleChrome/lighthouse-ci | 7 192 | v0.18.0, 2026-12-17 | 0.18.0 (2026-12-17) | 2026-12-17 | Apache-2.0 | 2 986 106 | `node >=22.19.0`: OK / CLI / OK | Herramienta oficial. `lhci autorun` con `staticDistDir` y aserciones (`categories:performance >= 0.95`, `accessibility = 1`) cubre RNF-01 y RNF-02. Puede subir a `temporary-public-storage` o guardar solo localmente (usar `filesystem` para cero terceros). Usa `lighthouse` 13.9.0 (31 390 ★, release v13.9.0 del 2026-12-17). |
| 2 | `treosh/lighthouse-ci-action` (GitHub Action) | 1 291 | v13, 2026-12-10 | n/a (Action) | 2026-12-10 | MIT | n/a | Corre en GH Actions; envuelve `@lhci/cli` | Menos YAML en el workflow, pero añade una dependencia de terceros en CI y ata la ejecución a GitHub (la reproducibilidad local se hace con `@lhci/cli` igualmente). |
| 3 | `unlighthouse` / harlan-zw/unlighthouse | 5 004 | v0.20.0, 2026-11-20 | 0.20.0 (2026-12-14) | 2026-12-16 | MIT | 45 603 | `node >=22.18.0`: OK / ESM / OK | Rastrea y audita **todo** el sitio (útil con cientos de páginas de artículos). Es pre-1.0, tiene poca adopción y sus aserciones de CI son menos maduras. Complemento posible para una auditoría semanal. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 9. Accesibilidad automatizada (axe)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `@axe-core/playwright` / dequelabs/axe-core-npm | 744 (motor axe-core: 8 037) | v4.14.1, 2026-11-24 | 4.14.1 (2026-11-24); `axe-core` 4.14.1 (2026-12-17) | 2026-11-24 (axe-core: 2026-12-17) | MPL-2.0 | 31 165 967 (axe-core: 129 652 681) | `node >=22.12.0`: OK / `exports` / OK | Reutiliza la suite E2E de Playwright. `withTags(['wcag2a','wcag2aa','wcag21aa','wcag22aa'])` y verificación de estados interactivos (menús, simuladores abiertos), no solo del HTML estático. |
| 2 | `pa11y-ci` / pa11y/pa11y-ci | 650 | 5.0.0, 2026-10-05 | 5.0.0 (2026-11-26) | 2026-11-01 | **LGPL-3.0-only** | 144 377 | `node ^22.13.0 \|\| >=24`: OK / CJS / OK (trae Puppeteer y Chrome) | Recorre un sitemap entero con el runner de axe o HTML_CodeSniffer, sin escribir pruebas. LGPL: aceptable como herramienta de desarrollo que no se distribuye. |
| 3 | `@axe-core/cli` / dequelabs/axe-core-npm | 744 | v4.14.1, 2026-11-24 | 4.14.1 (2026-11-24) | 2026-11-24 | MPL-2.0 | 92 078 | `node >=22.12.0`: OK / CLI / OK (requiere Chrome y ChromeDriver) | Rápido para auditar URLs sueltas. No prueba estados interactivos y gestionar ChromeDriver en CI es incómodo. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 10. Índice de legibilidad en español (Fernández-Huerta / INFLESZ)

**Hallazgo: no existe una librería JS/TS madura.** Lo más cercano en npm es el servidor MCP `@weaaare/mcp-a11y-readability` (38 descargas por semana) y separadores silábicos con muy poca adopción. En GitHub hay varios repos con 0–2 ★ creados en 2026. **Propuesta: implementarlo en casa** en `packages/legibilidad` (TS, sin dependencias): segmentación de oraciones y palabras, silabeo español por reglas (diptongos, hiatos con tilde, triptongos, grupos consonánticos inseparables) y las fórmulas Fernández-Huerta `206,84 − 0,60·P − 1,02·F` y Szigriszt-Pazos/INFLESZ `206,835 − 62,3·(S/P) − (P/F)`, donde P = sílabas por 100 palabras (Fernández-Huerta), S/P = sílabas por palabra y P/F = palabras por frase. Se validaría contra un **oráculo externo** (textstat en Python) con un corpus fijo, con una tolerancia de ±1 punto. Fórmulas y escala a confirmar en la fuente académica (Barrio-Cantalejo et al., 2008, para INFLESZ) antes de implementar.

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión (fecha) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **Implementación propia** (`packages/legibilidad`), con pruebas cruzadas contra `textstat` / textstat/textstat | textstat: 1 397 | textstat 0.7.13, 2026-02-18 | PyPI 0.7.13 (2026-02-18) | textstat: 2026-10-26 | código propio + textstat MIT | textstat (PyPI, pypistats): 222 107 | Propio: TS/ESM nativo / textstat: Python ≥ 3.6, solo en CI de verificación | Control total, cero dependencias y auditable. textstat incluye `fernandez_huerta` y `szigriszt_pazos` (verificado: `_fernandez_huerta.py`, `_szigriszt_pazos.py` y sus pruebas en el repo), así que sirve como oráculo independiente. |
| 2 | `silabajs` (solo el silabeo) + fórmulas propias / nicofrem/silabajs | 33 | v2.1.0, 2026-02-16 | 2.1.0 (2026-02-16) | 2026-02-16 | MIT en npm (GH no detecta licencia) | 115 | sin engines / ESM / OK | Ahorra el silabeo (maneja hiato, diptongo y triptongo), pero tiene muy poca adopción y un solo mantenedor. Útil como referencia o para pruebas cruzadas del silabeador propio. |
| 3 | `alejandromunozes/legibilidad` (Python, solo como referencia) | 46 | sin releases | n/a (no está en PyPI ni en npm) | 2016-12-29 (**abandonado**) | **GPL-3.0** | n/a | No aplica (Python) | Es la implementación de referencia más citada en español, pero lleva 10 años sin cambios y es GPL: **no copiar código**, solo contrastar resultados. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

Descartados: `venezuelau/spanish-readability` (0 ★, creado el 2026-05-31, no publicado en npm), `syllable-es` (1.0.1, 2017, 416/sem), `silabas` (2015, GPLv2), `separador-silabas` (2.4.1, sin licencia declarada, 92/sem).

## 11. Lint de Markdown y comprobación de enlaces rotos

### 11a. Lint de Markdown

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `markdownlint-cli2` / DavidAnson/markdownlint-cli2 | 1 007 | sin releases GH (solo npm) | 0.24.2 (2026-11-20) | 2026-11-20 | MIT | 3 000 900 | `node >=22`: OK / ESM / OK | Lo mantiene el autor de `markdownlint`. Se configura en un solo archivo (`.markdownlint-cli2.jsonc`), tiene integración con VS Code y es rápido. |
| 2 | `markdownlint-cli` / igorshubovych/markdownlint-cli | 1 111 | v0.50.1, 2026-11-22 | 0.50.1 (2026-11-22) | 2026-12-15 | MIT | 1 394 009 | `node >=22`: OK / ESM / OK | Usa el mismo motor con una interfaz clásica. Ninguna ventaja sobre cli2 en un proyecto nuevo. |
| 3 | `remark-lint` + `remark-cli` / remarkjs/remark-lint | 1 043 | remark-lint-no-unused-definitions@4.0.2, 2025-04-10 | remark-lint 10.0.1 (2025-01-27); remark-cli 12.0.1 (2024-04-30) | 2026-01-05 | MIT | 560 378; 916 887 | sin engines / ESM / OK | Basado en AST y extensible (sirve para reglas propias de lenguaje claro), pero hay que componer muchos plugins y lleva casi un año sin commits. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

### 11b. Enlaces rotos (sitio construido + URLs de fuentes en `data/`)

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `lychee` + `lycheeverse/lychee-action` | 4 215 (action: 538) | lychee-v0.24.2, 2026-05-01; action v2.9.0, 2026-07-09 | binario Rust (no está en npm) | 2026-12-14 (action: 2026-07-09) | Apache-2.0 (según GH, ambos repos) | n/a | No depende de Node; binario precompilado o Action | Muy rápido y asíncrono, con caché y reintentos. Lee HTML, Markdown **y texto plano/YAML**, así que una sola herramienta cubre el chequeo semanal de URLs de fuentes de RNF-10 y el del sitio. |
| 2 | `linkinator` / JustinBeckwith/linkinator | 1 297 | linkinator-v8.1.0, 2026-08-29 | 8.1.0 (2026-08-29) | 2026-11-28 | MIT | 251 318 | `node >=22`: OK / ESM / OK | Nativo de npm y fijable en el lockfile (mejor para RNF-11). Rastrea el `dist/` servido localmente y también Markdown. No lee URLs sueltas dentro de YAML. |
| 3 | `markdown-link-check` / tcort/markdown-link-check | 722 | v3.15.0, 2026-07-28 | 3.15.0 (2026-07-28) | 2026-10-22 | ISC | 237 073 | sin engines / CJS / OK | Solo procesa Markdown, uno por uno: alcance insuficiente para el sitio construido y para `data/`. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

## 12. Linter / formateador TS

| # | Paquete / repo | ★ | Release GH (tag, fecha) | Versión npm (time.modified) | Último commit | Licencia | Descargas/sem | Node 24 / ESM / pnpm | Comentario |
|---|---|---|---|---|---|---|---|---|---|
| 1 | `@biomejs/biome` / biomejs/biome | 26 394 | @biomejs/biome@2.6.11, 2026-12-12 | 2.6.11 (2026-12-12) | 2026-12-17 | MIT OR Apache-2.0 en npm (GH: Apache-2.0) | 33 023 581 | `node >=14.21.3`: OK / binario por dependencias opcionales, sin postinstall / OK | Lint y formato en un solo binario muy rápido (ayuda al CI gratuito), sin decenas de plugins. **Pendiente de verificar en el ADR:** soporte de archivos `.astro` (las plantillas) y de reglas con tipos (como `noFloatingPromises`) frente a typescript-eslint. |
| 2 | `eslint` + `typescript-eslint` + `prettier` / eslint/eslint, typescript-eslint/typescript-eslint, prettier/prettier | 27 708 / 16 489 / 52 818 | v10.17.0 (2026-12-11) / v8.76.0 (2026-12-14) / 3.10.3 (2026-12-14) | 10.17.0 / 8.76.0 (2026-12-17) / 3.10.3 | 2026-12-17 / 2026-12-18 / 2026-12-18 | MIT / MIT / MIT | 228 692 248 / 130 227 955 / 210 613 546 | eslint `^20.19 \|\| ^22.13 \|\| >=24`: OK / flat config ESM / OK | Lint con tipos completo y el ecosistema más grande (`eslint-plugin-astro`, reglas de a11y en JSX). Cuesta tres herramientas, más configuración y CI más lento. Es la opción si el ADR exige reglas con tipos estrictas o lint de plantillas Astro. |
| 3 | `oxlint` + `oxfmt` / oxc-project/oxc | 23 886 | oxlint_v1.98.0, 2026-12-14 | oxlint 1.98.0; oxfmt 0.83.0 (2026-12-14) | 2026-12-18 | MIT | 61 366 678; 38 108 763 | `node ^20.19.0 \|\| >=22.12.0`: OK / ESM / OK | Es el más rápido y crece mucho, pero `oxfmt` sigue en 0.x. Se suele usar junto a ESLint, no como reemplazo completo. |
| — | Consultado: 2026-12-17 vía gh api/npm | | | | | | | | |

---

## Riesgos y notas

1. **Repos archivados o abandonados**
   - `google/diff-match-patch`: **archivado** (último commit 2019). Usar el fork `@sanity/diff-match-patch` si hiciera falta.
   - `ajv-cli`: sin commits desde 2021 y sin publicaciones desde 2023. Validar con un script propio sobre `ajv`.
   - `fast-diff` (2023), `JackuB/diff-match-patch` (2022) y `alejandromunozes/legibilidad` (2016): inactivos.
   - Inactividad moderada: `minisearch` (último commit 2025-09), `remark-lint`/`remark-cli` (2025-01 / 2024-04) y `@resvg/resvg-js` (estable 2.6.2 de 2024-03; hay commits en 2026 y una 2.7.0-alpha). No bloquean, pero conviene vigilarlos.
2. **Licencias no permisivas** (todas son herramientas de build o de desarrollo; nada se distribuye enlazado en el sitio salvo lo que se indica):
   - **MPL-2.0** (copyleft débil, por archivo): `axe-core` y `@axe-core/*`, `@resvg/resvg-js`, `satori`. Se pueden usar sin problema; solo obliga a publicar cambios hechos *a sus archivos*. axe-core no se envía al navegador del usuario final, solo corre en CI.
   - **LGPL-3.0-only**: `pa11y-ci` (solo CI, aceptable).
   - **GPL-3.0**: `alejandromunozes/legibilidad`. **No copiar código** a la implementación propia; usarlo solo como contraste de resultados.
   - Licencias que GH no reconoce (NOASSERTION o ninguna) pero que npm declara MIT: `astro`, `typebox`, `canvas`, `silabajs`. Revisar el archivo LICENSE en el ADR.
3. **Scripts de instalación con pnpm** (bloqueados por defecto; hay que autorizarlos de forma explícita): `canvas` (prebuild-install/node-gyp), `puppeteer` (descarga Chrome), `cypress` (descarga su binario) y `esbuild` (dependencia de Astro y Vite). La configuración exacta en pnpm 12 (`allowBuilds`/`onlyBuiltDependencies`) está **por verificar** en su documentación. `sharp`, `@resvg/resvg-js`, `@biomejs/biome`, `oxlint` y `pagefind` usan binarios por dependencias opcionales, sin postinstall.
4. **Compatibilidad con Node 24**: todos los paquetes con `engines` admiten Node 24. Los mínimos más altos son `astro` (≥ 22.23.4), `@lhci/cli`/`lighthouse` (≥ 22.19) y `@sveltejs/kit` (≥ 22.17). Fijar `engines.node` a `>=24` en la raíz del monorepo.
5. **Cero terceros (RNF-07)**: en `@lhci/cli`, no usar `upload.target=temporary-public-storage` (sube los informes a Google); usar `filesystem`. Pagefind sirve todo desde el propio dominio. En Playwright, la aserción de red debe correr sobre el build de producción servido localmente.
6. **Zod 4**: el soporte nativo de JSON Schema hace innecesario `zod-to-json-schema`. Verificar el dialecto de salida (draft 2020-12 por defecto) y usar `ajv/dist/2020` para que el validador del CI coincida.
7. **Pre-1.0 o API inestable**: `flexsearch` 0.8.x, `unlighthouse` 0.20, `oxfmt` 0.83 y `satori` 0.67. Fijar versiones exactas (RNF-11).
8. **Legibilidad**: no hay librería madura. Implementarla en casa, con las fórmulas confirmadas en la fuente académica y pruebas cruzadas contra textstat (Python) en un corpus fijo.
9. **Pendientes de verificar en los ADR** (no se pudieron confirmar solo con metadatos): soporte de `.astro` en Biome; stemming en español y peso del índice de Pagefind con el corpus real; configuración de pnpm 12 para los scripts de instalación.
