# Matriz de trazabilidad

> Mantenida por `analista-requerimientos`. Estado: ✅ verificado (con evidencia ejecutada enlazada) · ⚠️ parcial · ❌ incumplido · ⏳ pendiente (fase o hito futuro, o veredicto del contradictor).
> Última actualización: 2026-12-17, gate F0 (HEAD `f1ec0c1` más los cambios del analista en `RF.md`, `RNF.md` y esta matriz).
> Hitos según el plan v2 ([`docs/plan/F1-F2.md`](../plan/F1-F2.md)) y [ADR-0010](../adr/0010-hito-f2-minimo.md): **A = F2-mínimo**, **B = F2-completo**.
> Evidencia principal del gate F0: [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt) (salida de `pwsh -NoProfile -File scripts/check-f0.ps1`, 0 fallas, más comprobaciones complementarias del analista). Los acentos aparecen mal codificados en esa salida por la página de códigos de la consola; no afecta el resultado.

## Fase 0

| Req. | Archivos | Prueba / verificación | Evidencia | Estado |
|---|---|---|---|---|
| RF-F0-01 | `LICENSE`, `LICENSE-CONTENT`, `README.md` § Licencia | `gh repo view --json visibility,licenseInfo`; `check-f0.ps1`; `grep` de la excepción | [`repo.txt`](../gates/evidencia/F0/repo.txt) (PUBLIC, MIT, reporte privado de vulnerabilidades activo); [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt) (MIT y CC BY 4.0 OK; `origin/main` = `f1ec0c1`; `LICENSE-CONTENT` sin mención de terceros: 0 coincidencias; la excepción está en `README.md:35`) | ⚠️ La excepción de datos de terceros no está en `LICENSE-CONTENT`, como pide el criterio, sino en el README. Se completa con un aviso `NOTICE` o un preámbulo antes del texto de la licencia, sin alterar el texto oficial de CC; preferiblemente antes del commit del gate y, a más tardar, en A.2 (cuando entra `data/terceros/`) |
| RF-F0-02 | `CLAUDE.md` | `check-f0.ps1` (sección del protocolo) + revisión del contradictor | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt) (parte automática OK). El analista leyó los principios 1–9, el protocolo y las decisiones del autor | ⏳ Pendiente del veredicto del contradictor (`F0-contradictor.md`) |
| RF-F0-03 | `.claude/agents/*.md` | `check-f0.ps1` | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 5/5 agentes con `name`, `description` y `tools` | ✅ |
| RF-F0-04 | `docs/requerimientos/RF.md`, `RNF.md`, esta matriz | `check-f0.ps1` (columnas y conteo) + revisión del analista | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 35 filas RF y 16 RNF, 0 con columnas faltantes, 0 ID duplicados; nueva corrida después de las correcciones al final del archivo; [`F0-analista-requerimientos.md`](../gates/F0-analista-requerimientos.md) | ✅ (hallazgos de fondo H1–H4 en el veredicto; no impiden el criterio de F0) |
| RF-F0-05 | `docs/verificacion/F0-hechos-de-partida.md`, `F0-fuentes-votaciones.md` | `check-f0.ps1` (existencia) + conteo de columnas de la tabla | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 15/15 filas con valor encontrado, URL, tipo, fecha y estado; 15/15 con `http` en la columna de fuente | ✅ en estructura. La exactitud del contenido la juzga el contradictor; los pendientes quedan declarados en el propio documento (texto del Decreto 1948, 161 artículos sin confirmar en el PDF) |
| RF-F0-06 | `docs/dependencias/*.md` | `check-f0.ps1` (fecha) + comprobación puntual + contradictor | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt) (2 inventarios con fecha); [`dependencias-spot-check.txt`](../gates/evidencia/F0/dependencias-spot-check.txt) (7 paquetes npm y 4 repositorios) | ⏳ Pendiente del veredicto del contradictor (el criterio incluye su revisión) |
| RF-F0-07 | `docs/adr/0001…0010` | `check-f0.ps1` | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 10 ADR (mínimo 5), todos con objeción y respuesta no vacías, ninguno con "decisión reabierta" | ✅ (formato). Si las respuestas bastan lo decide el contradictor; ADR-0010 lo dice explícitamente |
| RF-F0-08 | `docs/plan/F1-F2.md`, `registro-tiempos.md` | Revisión del analista | [`F1-F2.md`](../plan/F1-F2.md) (tareas, dependencias, riesgos, estimados O/P/Pe, ruta crítica); [`F0-analista-requerimientos.md`](../gates/F0-analista-requerimientos.md) § Hallazgos H1 | ⚠️ Cumple la forma, pero 9 requisitos de los hitos A y B no tienen tarea ni estimado (H1). Se corrige al iniciar F1 (paso 1 del protocolo, antes de A.1) |
| RF-F0-09 | Documentos de comunidad y `.github/ISSUE_TEMPLATE/` | `check-f0.ps1` | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 8/8 documentos y 4/4 plantillas | ✅ (además existe `dato-congresista.yml`, que el script no verifica; ver H5) |
| RF-F0-10 | (ausencia de código versionado) | `check-f0.ps1` + `git ls-files` | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 0 archivos versionados bajo `apps/`, `packages/`, `src/`, `pipeline/` ni `package.json`; `pipeline/` en `.git/info/exclude` (línea 8) | ✅ |
| RF-F0-11 | `docs/gates/evidencia/F0/` | `check-f0.ps1` (conteo) + revisión de cabeceras | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 9 archivos (≥ 5), cada uno con comando o fuente y fecha en la cabecera | ✅ (el script solo cuenta archivos; ver H5) |
| RF-15 (plantilla) | `.github/ISSUE_TEMPLATE/error-contenido.yml` | `check-f0.ps1`: campos `articulo`, `version`, `capa` | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt): 3/3 campos | ✅ |
| RF-16 (borrador) | `docs/METODOLOGIA.md`, `docs/POLITICA-EDITORIAL.md` | `check-f0.ps1` (existencia) + revisión del contradictor (objeción 13: alinear con ADR-0004 y ADR-0009) | [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt) (existen) | ⏳ Pendiente del veredicto del contradictor |

## Fases 1–9

"Fase / hito" indica dónde se verifica cada parte. "Sin tarea" significa que el plan v2 no tiene una tarea ni un estimado para esa parte (hallazgo H1).

| Req. | Fase / hito | Archivos | Prueba prevista | Evidencia | Estado |
|---|---|---|---|---|---|
| RF-01 | B (capa 4 y página: B.2, B.5); F3 (capas 1–3) | `data/articulos/`, páginas de ficha | `check-cobertura-articulos`, `e2e/ficha` | — | ⏳ |
| RF-02 | A (documentos con fuente y hash: A.4); B (versiones extraídas y selector: B.2, B.5) | `data/versiones/` | esquema, `e2e/selector-version` | — | ⏳ |
| RF-03 | B (diff: B.5); F3 (explicación) | comparador | `diff.test`, `e2e/comparador` | — | ⏳ |
| RF-04 | A (datos y tabla de estado: A.6, A.7); B (filtro por estado: B.5) | `data/articulos/*.estado` | esquema, `filtros.test` | — | ⏳ |
| RF-05 | B (tema, estado, corporación: B.5); F3 (perfil, impacto) | filtros | `filtros.test`, `e2e/filtros` | — | ⏳ |
| RF-06 | B (B.5, Pagefind) | buscador | `e2e/buscador` | — | ⏳ |
| RF-07 | F3, F6, F7 | `data/perfiles.yaml`, mapeo | `mapeo-perfiles.test` | — | ⏳ |
| RF-08 | F5 | simuladores | `simuladores/*.test` | — | ⏳ |
| RF-09 | A (A.5, A.7) | `data/tramite/hitos.yaml`, portada | `hitos.test`, `e2e/portada` | — | ⏳ |
| RF-10 | A (totales con `tipo_fuente`: A.5); F4 (nominales, bancadas, cohesión) | `data/votaciones/` | `votaciones.test`, `e2e/votaciones` | — | ⏳ |
| RF-11 | B (datos: B.4); F4 (vista) | `data/congresistas.yaml`, `data/terceros/` | `check-congresistas` | — | ⏳ |
| RF-12 | F4 | `data/posiciones/` | `check-posiciones` | — | ⏳ |
| RF-13 | B (glosario) — **sin tarea**; F3 (enlazado automático) | `data/glosario.yaml` | `glosario.test` | — | ⏳ |
| RF-14 | F3 | plantillas SVG | `svg.test`, axe | — | ⏳ |
| RF-15 | F0 (plantilla, ✅ arriba); A (enlace general, ADR-0010 punto 6) — **sin tarea**; B (botón por ficha) — **sin tarea** | botón reportar | `reportar-error.test` | — | ⏳ |
| RF-15b | A — **sin tarea**; bloqueado por el correo público que define el autor | enlace `mailto:` | `reportar-error.test` | — | ⏳ |
| RF-16 | F0 (borrador, ⏳ arriba); A (página: A.7) | página de metodología | `e2e/pie` | — | ⏳ |
| RF-17 | A (esquemas: A.2); subconjunto publicado en `/api/v1/` — **sin tarea ni hito**; F6 (completa) | `/api/v1/` | `check-api` | — | ⏳ |
| RF-18 | F6 | `packages/mcp` | pruebas por herramienta | — | ⏳ |
| RF-19 | F7 | `docker/` | `smoke-test.sh` | — | ⏳ |
| RF-20 | F3, F4 | workflows del pipeline | pruebas con fixtures | — | ⏳ |
| RF-21 | F9 | `data/proyecto.yaml` | `modo-archivo.test` | — | ⏳ |
| RF-22 | B (URL estable y texto para WhatsApp) — **sin tarea**; F3 (imagen OG) | OG, compartir | `og.test`, `e2e/compartir` | — | ⏳ |
| RF-23 | F0 (plantilla `dato-congresista.yml` existe; ver [`check-f0-analista.txt`](../gates/evidencia/F0/check-f0-analista.txt)); A (página y enlace en el pie) — **sin tarea**; depende del correo del autor | página de rectificación, `.github/ISSUE_TEMPLATE/dato-congresista.yml` | `e2e/pie` | — | ⏳ |
| RF-24 | B — **sin tarea** | página "Correcciones" | `correcciones.test` | — | ⏳ |
| RNF-01 | A (A.8: Lighthouse CI sobre las plantillas del hito); B (plantillas de ficha, comparador, buscador) | `lighthouserc`, `scripts/check-peso.ts` | Lighthouse CI | — | ⏳ |
| RNF-02 | A (A.8, con NVDA y TalkBack); B; F8 (revisión completa) | `e2e/a11y.spec.ts` | axe, Lighthouse, teclado | — | ⏳ |
| RNF-03 | F3 | `legibilidad` | `legibilidad.test` | — | ⏳ |
| RNF-04 | F3 | lista de términos, clasificador | `neutralidad.test` | — | ⏳ |
| RNF-05 | F3 | anclas de citas | `citas.test` | — | ⏳ |
| RNF-06 | F3 | ejemplos | `ejemplos.test` | — | ⏳ |
| RNF-07 | A (A.8 local, A.9 producción); B | `e2e/privacidad.spec.ts` | intercepción de red | — | ⏳ |
| RNF-08 | A (A.9: hosting $0); F3 (costo de IA) | hosting, log del pipeline | `costos.test` | — | ⏳ |
| RNF-09 | A (A.1, A.3) | configuración de TS, lint y cobertura | CI | — | ⏳ |
| RNF-10 | A (A.2) | esquemas, `check-datos`, `check-enlaces` | CI | — | ⏳ |
| RNF-11 | A (A.1, A.3); F7 (Docker) | `reproducibilidad.yml` | CI en contenedor limpio | — | ⏳ |
| RNF-12 | A (A.1, A.3) | `scraper/http.test.ts`, `e2e/csp.spec.ts` | CI | — | ⏳ |
| RNF-13 | A (A.4) | `ingesta/resiliencia.test.ts` | fuente simulada caída | — | ⏳ |
| RNF-14 | A (A.9: dos hostings) | `deploy-*.yml` | humo contra cada URL | — | ⏳ |
| RNF-15 | A — **sin tarea**; depende de quién captura y aprueba (decisión del autor, ADR-0009) | `scripts/latencia.ts`, marcas de tiempo en el esquema (A.2) | marcas de tiempo t0/t1 | — | ⏳ |
| RNF-16 | A — **sin tarea de prueba** (A.7 pide "sin JS", A.8 no incluye `sin-js` ni `red-lenta`); B (ficha) | `e2e/sin-js.spec.ts`, `e2e/red-lenta.spec.ts` | Playwright sin JS y con 3G | — | ⏳ |
