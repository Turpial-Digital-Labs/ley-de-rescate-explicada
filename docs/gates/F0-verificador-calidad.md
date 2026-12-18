# Gate F0 — verificador-calidad

- **Fecha de medición:** 2026-12-17 (22:08–22:25, hora de Colombia)
- **Commit medido:** `f1ec0c148899f1259bd74bd6d1454c88f21bf7dd` (HEAD). Mientras medía, otros agentes modificaron el árbol de trabajo (8 archivos versionados más archivos nuevos en `docs/gates/`), así que también medí el **árbol de trabajo** sin commit.
- **Fase:** F0, sin código de producto. No aplican los RNF-01…16 que requieren build; se miden los criterios de F0.
- **Evidencia en crudo:** [`evidencia/F0/`](evidencia/F0/), archivos con prefijo `verificador-`; los terminados en `-arbol` corresponden al árbol de trabajo.

## Resultado

| Criterio | Umbral | HEAD `f1ec0c1` | Árbol de trabajo (sin commit) | Evidencia |
|---|---|---|---|---|
| `scripts/check-f0.ps1` | 0 fallas | ✅ 0 fallas (54 OK) | ❌ 1 falla: `[FALLA] GATE - árbol de trabajo = HEAD en archivos evaluados (20 cambios sin commit)` (55 OK). La comprobación nueva del script exige un commit limpio. | [`verificador-check-f0.txt`](evidencia/F0/verificador-check-f0.txt), [`verificador-check-f0-arbol.txt`](evidencia/F0/verificador-check-f0-arbol.txt) |
| Markdown sin errores reales (42 `.md` versionados, markdownlint-cli2 0.24.2) | 0 errores reales | ✅ 0 reales; 973 de estilo | ✅ 0 reales; 973 de estilo | [`verificador-markdownlint.txt`](evidencia/F0/verificador-markdownlint.txt), [`verificador-markdownlint-arbol.txt`](evidencia/F0/verificador-markdownlint-arbol.txt) |
| Enlaces internos relativos | 0 rotos | ❌ 3 rotos de 43 | ✅ 0 rotos de 67 (con la corrección de `README.md:29`) | [`verificador-enlaces-internos-antes.txt`](evidencia/F0/verificador-enlaces-internos-antes.txt), [`verificador-enlaces-internos.txt`](evidencia/F0/verificador-enlaces-internos.txt) |
| YAML de `.github/ISSUE_TEMPLATE/*.yml` | 6/6 válidos | ✅ 6/6 | ✅ 6/6 | [`verificador-yaml.txt`](evidencia/F0/verificador-yaml.txt), [`verificador-yaml-arbol.txt`](evidencia/F0/verificador-yaml-arbol.txt) |
| Repositorio público con licencia MIT | `PUBLIC` y `mit` | ✅ `{"licenseInfo":{"key":"mit","name":"MIT License"},"visibility":"PUBLIC"}` | (no depende del árbol) | [`verificador-gh-repo.txt`](evidencia/F0/verificador-gh-repo.txt) |
| Enlaces externos citados como fuente (no reprueba) | Se reportan | 123 URL: 114 con 200, 1 con 404, 2 con error, 6 omitidas | igual | [`verificador-enlaces-externos.txt`](evidencia/F0/verificador-enlaces-externos.txt) |

## Decisión

**RECHAZADO sobre `f1ec0c1`** (reemplazada: ver [Re-medición sobre df87c00](#re-medición-sobre-df87c00), **APROBADO**). Ningún estado medido cumple todos los umbrales a la vez:

- en HEAD `f1ec0c1` hay 3 enlaces internos rotos;
- en el árbol de trabajo, donde esos enlaces ya están resueltos, `check-f0.ps1` da 1 falla porque hay cambios sin commit.

Para aprobar: hacer commit de los cambios (incluido este documento y su evidencia) y volver a medir sobre el nuevo commit `check-f0.ps1` y los enlaces internos. Los demás criterios no dependen de esos cambios o ya pasan en ambos estados.

## Detalle

### Markdown (paso 2)

Comando, ejecutado desde `%LOCALAPPDATA%\ley-rescate\mdlint` (fuera del repo, sin `package.json` ni `node_modules` en el proyecto), con rutas absolutas literales (`:<ruta>`):

```text
npx --yes markdownlint-cli2@0.24.2 --config %LOCALAPPDATA%/ley-rescate/mdlint/.markdownlint-cli2.jsonc :<ruta-absoluta> ...
Linting: 42 files
Summary: 973 issues in 36 files
```

Configuración: todas las reglas por defecto activas excepto **MD013** (longitud de línea), que se desactivó porque es solo de estilo: las tablas y las URL largas no se pueden partir sin romperse.

| Regla | Hallazgos | Clasificación |
|---|---|---|
| MD060 table-column-style | 780 | Estilo (espacio alrededor de `\|` y alineación). La tabla se ve igual. |
| MD034 no-bare-urls | 144 | Estilo (GFM enlaza solo las URL sueltas) |
| MD032 blanks-around-lists | 17 | Estilo (en CommonMark la lista puede cortar el párrafo) |
| MD029 ol-prefix | 11 | Estilo. Numeración continua 4…14 entre secciones de `F0-contradictor-objeciones-generales.md` a propósito; CommonMark respeta el número inicial. |
| MD022 blanks-around-headings | 7 | Estilo |
| MD041 first-line-heading | 6 | Estilo. Los agentes empiezan con frontmatter y prosa; la plantilla de PR empieza en `##`. |
| MD040 fenced-code-language | 3 | Estilo |
| MD031 blanks-around-fences | 2 | Estilo |
| MD036 no-emphasis-as-heading | 1 | Estilo |
| MD033 no-inline-html | 1 | Ver observación 1 |
| MD012 no-multiple-blanks | 1 | Estilo (`CLAUDE.md:41`) |

Cero hallazgos en las reglas de errores reales: MD051, MD024, MD055, MD056, MD042, MD011 (enlace invertido), MD039 (espacios dentro del texto del enlace).

### Enlaces internos (paso 3)

Script propio (`%LOCALAPPDATA%\ley-rescate\scripts\links_internos.py`, ejecutado con `python -I` del venv): extrae `[...](destino)` y las definiciones de referencia de los 42 `.md` versionados, salta bloques de código, código en línea, esquemas (`http:`, `mailto:`…) y fragmentos `#...`, y revisa que el archivo destino exista.

HEAD `f1ec0c1`: 3 rotos de 43.

1. `README.md:29` → `../../issues/new/choose`. Solo funciona al verse en github.com y apunta fuera del repo en un clon. **Corregido:** se cambió por `https://github.com/Turpial-Digital-Labs/ley-de-rescate-explicada/issues/new/choose`.
2. `docs/requerimientos/matriz-trazabilidad.md:10` → `../gates/F0-verificador-calidad.md`, que este documento crea.
3. `docs/requerimientos/matriz-trazabilidad.md:11` → `../gates/F0-contradictor.md`, un veredicto que todavía no existe.

Árbol de trabajo (22:17): 0 rotos de 67. El analista reescribió la matriz en paralelo; el enlace a `F0-contradictor.md` ya no aparece (ahora va como texto: "Pendiente del veredicto del contradictor").

### Enlaces externos (paso 4)

Fuentes: `docs/verificacion/*.md`, `docs/adr/*.md`, `docs/dependencias/*.md`, `docs/PROMPT-ERRATAS.md`. Las peticiones se hicieron una tras otra (sin concurrencia), con al menos 3,2 s entre peticiones al mismo host, timeout de 20 s, el `User-Agent` indicado, HEAD primero y GET si HEAD devolvía ≥ 400. Corrida del 2026-12-17 entre 22:10:26 y 22:16:35 (-05:00).

| Estado | URL | Código / error | Citada en |
|---|---|---|---|
| Caído | `https://docs.openwebui.com/features/mcp` | 404 (HEAD y GET) | `docs/dependencias/inventario-datos-ia-hosting.md` |
| Error | `https://normograma.dian.gov.co/dian/compilacion/docs/resolucion_dian_0238_2025.htm` | `ConnectTimeout` (20 s) | `docs/verificacion/F0-fuentes-votaciones.md` |
| Error | `https://www.funcionpublica.gov.co/eva/gestornormativo/norma.php?i=41188` | `CERTIFICATE_VERIFY_FAILED` (al servidor le falta el certificado intermedio; no se desactivó la verificación TLS) | `docs/verificacion/F0-hechos-de-partida.md` |
| 200, pero redirige a la portada | `https://senado.gov.co/index.php/transparencia/datos-abiertos/documentos` → `https://www.senado.gov.co/` | 200 | `docs/verificacion/F0-fuentes-votaciones.md` |

Omitidas (6): 2 de `duvaliertributaria.pages.dev` y 2 de `apicongresovisible`, por instrucción; 1 plantilla (`.../last-week/PAQUETE`); 1 URL que el extractor truncó en el paréntesis (`datos.gov.co/resource/ucmr-52df.json?$select=max(fecha...`). Su recurso base `.../ucmr-52df.json` respondió 200.

## Observaciones (no reprueban)

1. `.claude/agents/analista-requerimientos.md:11` contiene `F<n>` sin comillas invertidas. GitHub lo toma como etiqueta HTML y muestra solo "F". En crudo, que es como lo lee el agente, está bien. No lo corregí porque es configuración de agentes; se sugiere `` `F<n>` ``.
2. Cuando el contradictor cree `F0-contradictor.md`, conviene volver a correr la verificación de enlaces internos para la matriz.
3. Las 4 URL de la tabla de enlaces externos deben abrir issue según RNF-10 o reemplazarse por la fuente vigente.
4. Los 973 hallazgos de estilo se pueden resolver con `markdownlint-cli2 --fix` y una configuración versionada en F1, cuando ya haya `package.json`.

## Corrección aplicada en esta verificación

- `README.md:29`: el enlace relativo `../../issues/new/choose` pasa a la URL absoluta del selector de issues. Es el único cambio que hice a archivos versionados. Los demás cambios del árbol de trabajo son de otros agentes.

## Re-medición sobre df87c00

- **Fecha:** 2026-12-17, 22:19 (-05:00)
- **Commit medido:** `df87c0090fb9be6fd6bfbf6e6e13a37b9a09d8ac`, con el árbol de trabajo limpio (`git status --short` vacío en el encabezado de cada evidencia).
- **Alcance:** check-f0, enlaces internos, markdownlint (solo errores reales) y YAML. Los enlaces externos y el estado del repo conservan la medición anterior porque no dependen de este commit.

| Criterio | Umbral | Valor medido en `df87c00` | Estado | Evidencia |
|---|---|---|---|---|
| `scripts/check-f0.ps1` | 0 fallas | 0 fallas (56 `[OK]`, incluida `GATE - árbol de trabajo = HEAD`), exit 0 | ✅ | [`verificador-check-f0-df87c00.txt`](evidencia/F0/verificador-check-f0-df87c00.txt) |
| Enlaces internos relativos (45 `.md` versionados) | 0 rotos | 0 rotos de 95 | ✅ | [`verificador-enlaces-internos-df87c00.txt`](evidencia/F0/verificador-enlaces-internos-df87c00.txt) |
| Markdown, errores reales (markdownlint-cli2 0.24.2, sin MD013) | 0 | 0 (MD051, MD024, MD055, MD056, MD042, MD011 y MD039 en cero); 1035 hallazgos de estilo, 842 de ellos MD060 | ✅ | [`verificador-markdownlint-df87c00.txt`](evidencia/F0/verificador-markdownlint-df87c00.txt) |
| YAML de `.github/ISSUE_TEMPLATE/*.yml` | 6/6 válidos | 6/6 válidos, 0 fallas | ✅ | [`verificador-yaml-df87c00.txt`](evidencia/F0/verificador-yaml-df87c00.txt) |
| Repositorio público con licencia MIT | `PUBLIC` y `mit` | sin cambios: `PUBLIC`, `mit` (medición anterior) | ✅ | [`verificador-gh-repo.txt`](evidencia/F0/verificador-gh-repo.txt) |
| Enlaces externos (no reprueba) | Se reportan | sin cambios: 114 con 200, 1 con 404, 2 con error, 6 omitidas | informativo | [`verificador-enlaces-externos.txt`](evidencia/F0/verificador-enlaces-externos.txt) |

Nota de método: en el primer intento, `check-f0.ps1` dio 1 falla (`GATE`, "1 cambios sin commit"). La redirección del shell había creado el archivo de evidencia dentro de `docs/` antes de que el script corriera, y el script lo contó como cambio. Lo repetí escribiendo la salida fuera del repo y copiándola después: 0 fallas. Ambos resultados quedan en el archivo de evidencia. Recomendación para F1: que el script ignore `docs/gates/evidencia/` o que su salida se guarde fuera del árbol.

Sin corregir (no modifiqué ningún archivo fuera de `docs/gates/`):

- `.claude/agents/analista-requerimientos.md:11` sigue con `F<n>` sin comillas invertidas (MD033; GitHub muestra solo "F"). Es de estilo y no reprueba.
- Siguen pendientes los 4 enlaces externos de la sección de enlaces externos (issue según RNF-10).

### Decisión sobre df87c00

**APROBADO.** Los cinco criterios que reprueban F0 cumplen el umbral sobre `df87c00`.
