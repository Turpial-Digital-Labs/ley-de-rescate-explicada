# Matriz de trazabilidad

> Mantenida por `analista-requerimientos`. Estado: ✅ verificado (con evidencia ejecutada) · ⚠️ parcial · ❌ incumplido · ⏳ pendiente (fase futura).
> Última actualización: 2026-12-17 (gate F0).

## Fase 0

| Req. | Archivos | Prueba / verificación | Evidencia | Estado |
|---|---|---|---|---|
| RF-F0-01 | `LICENSE`, `LICENSE-CONTENT` | `gh repo view --json visibility,licenseInfo` | [`docs/gates/F0-verificador-calidad.md`](../gates/F0-verificador-calidad.md) | ⏳ |
| RF-F0-02 | `CLAUDE.md` | Revisión del contradictor | [`docs/gates/F0-contradictor.md`](../gates/F0-contradictor.md) | ⏳ |
| RF-F0-03 | `.claude/agents/*.md` | `scripts/check-f0.ps1` | F0-verificador-calidad | ⏳ |
| RF-F0-04 | `docs/requerimientos/RF.md`, `RNF.md` | `scripts/check-f0.ps1` + analista | F0-analista-requerimientos | ⏳ |
| RF-F0-05 | `docs/verificacion/F0-hechos-de-partida.md` | Revisión del contradictor | F0-contradictor | ⏳ |
| RF-F0-06 | `docs/dependencias/*.md` | Revisión del contradictor + verificador | F0-contradictor | ⏳ |
| RF-F0-07 | `docs/adr/*.md` | `scripts/check-f0.ps1` | F0-verificador-calidad | ⏳ |
| RF-F0-08 | `docs/plan/F1-F2.md` | Revisión del analista | F0-analista-requerimientos | ⏳ |
| RF-F0-09 | Documentos de comunidad y `.github/ISSUE_TEMPLATE/` | `scripts/check-f0.ps1` | F0-verificador-calidad | ⏳ |
| RF-F0-10 | (ausencia de código) | `scripts/check-f0.ps1` | F0-verificador-calidad | ⏳ |
| RF-15 (plantilla) | `.github/ISSUE_TEMPLATE/error-contenido.yml` | Validez YAML + campos artículo/versión/capa | F0-verificador-calidad | ⏳ |
| RF-16 (borrador) | `docs/METODOLOGIA.md`, `docs/POLITICA-EDITORIAL.md` | Revisión del contradictor | F0-contradictor | ⏳ |

## Fases 1–9

| Req. | Fase(s) | Archivos | Prueba prevista | Evidencia | Estado |
|---|---|---|---|---|---|
| RF-01 | F1, F2, F3 | `data/articulos/`, páginas de ficha | `check-cobertura-articulos`, `e2e/ficha` | — | ⏳ |
| RF-02 | F1, F2 | `data/versiones/` | esquema, `e2e/selector-version` | — | ⏳ |
| RF-03 | F2, F3 | comparador | `diff.test`, `e2e/comparador` | — | ⏳ |
| RF-04 | F1, F2 | `data/articulos/*.estado` | esquema, `filtros.test` | — | ⏳ |
| RF-05 | F2, F3 | filtros | `filtros.test`, `e2e/filtros` | — | ⏳ |
| RF-06 | F2 | buscador | `e2e/buscador` | — | ⏳ |
| RF-07 | F3, F6, F7 | `data/perfiles.yaml`, mapeo | `mapeo-perfiles.test` | — | ⏳ |
| RF-08 | F5 | simuladores | `simuladores/*.test` | — | ⏳ |
| RF-09 | F1, F2 | `data/tramite/hitos.yaml`, portada | `hitos.test`, `e2e/portada` | — | ⏳ |
| RF-10 | F4 | `data/votaciones/` | `votaciones.test`, `e2e/votaciones` | — | ⏳ |
| RF-11 | F1, F4 | `data/congresistas.yaml` | `check-congresistas` | — | ⏳ |
| RF-12 | F4 | `data/posiciones/` | `check-posiciones` | — | ⏳ |
| RF-13 | F2, F3 | `data/glosario.yaml` | `glosario.test` | — | ⏳ |
| RF-14 | F3 | plantillas SVG | `svg.test`, axe | — | ⏳ |
| RF-15 | F2 | botón reportar | `reportar-error.test` | — | ⏳ |
| RF-16 | F2 | página metodología | `e2e/pie` | — | ⏳ |
| RF-17 | F2, F6 | `/api/v1/` | `check-api` | — | ⏳ |
| RF-18 | F6 | `packages/mcp` | pruebas por herramienta | — | ⏳ |
| RF-19 | F7 | `docker/` | `smoke-test.sh` | — | ⏳ |
| RF-20 | F3, F4 | workflows del pipeline | pruebas con fixtures | — | ⏳ |
| RF-21 | F9 | `data/proyecto.yaml` | `modo-archivo.test` | — | ⏳ |
| RF-22 | F2, F3 | OG, compartir | `og.test`, `e2e/compartir` | — | ⏳ |
| RNF-01…RNF-14 | ver `RNF.md` (columna "Desde") | — | ver `RNF.md` | — | ⏳ |
