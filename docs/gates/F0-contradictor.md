# Gate F0 — Veredicto del contradictor

- **Fecha:** 2026-12-17
- **Commit evaluado:** `a714a74`, con el árbol limpio antes de esta revisión. Los únicos cambios de esta revisión son este archivo y la sección nueva de ADR-0002.
- **Leído antes de juzgar:**
  - los veredictos del [analista](F0-analista-requerimientos.md), del [revisor](F0-revisor-codigo.md) y del [verificador](F0-verificador-calidad.md) (incluida la re-medición sobre `df87c00`);
  - las [respuestas generales](F0-respuestas-objeciones-generales.md);
  - la sección "Respuesta" de ADR-0001 a ADR-0010;
  - los archivos que esas respuestas dicen haber cambiado. Cada cambio se comprobó en el archivo; no se dio por bueno lo que decía la respuesta.
- **Evidencia propia:**
  - `pwsh -NoProfile -File scripts/check-f0.ps1` sobre `a714a74`, con el árbol limpio: **0 fallas, exit 0**. Coincide con [`verificador-check-f0-df87c00.txt`](evidencia/F0/verificador-check-f0-df87c00.txt). La salida no se archiva porque el alcance de esta revisión solo permite modificar dos archivos.
  - `gh label list`: existen las etiquetas `rectificacion`, `prioridad-alta`, `accesibilidad`, `datos` y `contenido` (I-3 del revisor, resuelto).
  - Lectura de los términos de Cloudflare: está en [ADR-0002, § Lectura de términos de Cloudflare](../adr/0002-hosting.md#lectura-de-términos-de-cloudflare-contradictor-2026-12-17).
- **Aviso:** con estos dos archivos sin commit, `check-f0.ps1` da 1 falla (`GATE`, árbol ≠ HEAD) hasta que se haga el commit del gate. Es lo esperado.

## Veredictos de los otros agentes

| Agente | Decisión | ¿Con evidencia? | Observación del contradictor |
|---|---|---|---|
| Analista | APROBADO (sobre `f1ec0c1`) | Sí: [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | Comprobé en `df87c00` que se corrigieron sus dos ⚠️:<br>- RF-F0-01: preámbulo de excepción en `LICENSE-CONTENT`;<br>- RF-F0-08: tareas A.7b y B.5b agregadas.<br>H4 también está corregido: RNF-09 y RNF-12 cubren Python. |
| Revisor | APROBADO (sobre `f1ec0c1`), con I-1…I-4 por corregir | Sí: ejecuciones descritas y reproducidas | Comprobado en HEAD:<br>- I-1: `$idsRf15 -eq 3` entre paréntesis;<br>- I-2: comprobación `GATE` con `git status`;<br>- I-3: etiquetas creadas;<br>- I-4: `dato-congresista.yml` ya no promete un correo inexistente.<br>Los cuatro están resueltos. |
| Verificador | RECHAZADO sobre `f1ec0c1`; **APROBADO** sobre `df87c00` | Sí: 4 archivos `*-df87c00.txt` | `a714a74` solo agrega su documento y su evidencia. |

Ningún agente aprobó sin evidencia. No hay motivo de veto en este punto.

## Tabla de objeciones

Leyenda: **R** = resuelta (con evidencia o con un cambio comprobado en el archivo) · **P** = resuelta con pendiente declarado (fase y dueño) · **N** = no resuelta.
"Claude Code" es la sesión que implementa la fase. "Autor" es el Ing. Vesga.

### ADR-0001 — Stack del sitio

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | Pagefind sin probar en español; RF-06 ambiguo | P | RF-06 reescrito (CPU < 200 ms; total en 4G < 1 s), comprobado en `RF.md`. Prueba de concepto y MiniSearch medido: plan B.5, Claude Code |
| 2 | Diff plano frente a tablas y lectores de pantalla | R | RF-03 enmendado (celda por celda, marcadores con texto, E2E del árbol de accesibilidad) |
| 3 | Framework y hosting en la misma empresa | P | Regla `output: 'static'` sin adaptador (Respuesta). Citar quién es dueño de Astro: A.1, Claude Code. La prueba de portabilidad en CI no está escrita en el plan: agregarla a A.1 o A.8 |
| 4 | Decisiones abiertas; escala del build | P | Biome en A.1 y build sintético 161 × 8 en B.6, ambos en el plan. Claude Code |

### ADR-0002 — Hosting

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | No se leyeron los términos de Cloudflare | **R** | Leídos y citados en esta revisión (ver la sección de Cloudflare abajo). Estado "recomendación provisional" comprobado |
| 2 | El CDN puede romper RNF-07 | P | RNF-07 extendido a producción y espejo (comprobado en `RNF.md`). Lista de ajustes apagados, con captura: A.9, Claude Code + autor (acceso a la cuenta) |
| 3 | El espejo no respalda nada sin dominio propio | P | Declaración explícita en la Respuesta. **La lectura de términos lo agrava:** Cloudflare puede cambiar el subdominio `*.pages.dev` o `*.workers.dev` (Developer Platform, §7). Dominio: autor. `canonical` y Open Graph por entorno: A.9 y B.5b, Claude Code |
| 4 | Pages frente a Workers; dueño de la cuenta | P | Leído: Cloudflare recomienda **Workers** para sitios nuevos. Actualizar el título, la Decisión y RNF-14 de ADR-0002 antes de presentarle la decisión al autor: Claude Code. Cuenta a nombre de la SAS con dos administradores: autor |

### ADR-0003 — Ingesta

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | Motor de PDF sin un PDF real | P | Motor en estado "propuesto" (comprobado). Benchmark B.1, Claude Code |
| 2 | Respaldo de OCR incoherente; detección por documento | P | B.1: decidir un solo respaldo, con licencia de toda la cadena y OCR por página. Claude Code |
| 3 | AGPL sobredimensionada | R | Análisis de distribución y red escrito en la Respuesta 3: PyMuPDF se queda. Salió de la ruta crítica (no hay tarea de reemplazo en el plan v2) |
| 4 | Evidencia no archivada; pipeline sin línea base | R | [`pipeline-pytest.txt`](evidencia/F0/pipeline-pytest.txt), [`pipeline-pip-install.txt`](evidencia/F0/pipeline-pip-install.txt) y [`pipeline-linea-base-sha256.txt`](evidencia/F0/pipeline-linea-base-sha256.txt) (zip fuera de OneDrive, con su SHA-256) |
| 5 | El User-Agent no identifica | P | A.3 con TDD, Claude Code. El contacto depende del correo del autor |

### ADR-0004 — Votaciones

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | Comunicado frente a acta; plausibilidad | R | Jerarquía en `CLAUDE.md` § Fuentes, RF-10, `METODOLOGIA.md` §1 y `PROMPT-ERRATAS.md` (58–38 frente a 58–32 "en revisión") |
| 2 | Modelo de voto incompleto | R | RF-10: los 6 sentidos de voto, modo, `mayoria_requerida` y correcciones del acta. Fixtures con un acta real: antes de F4 |
| 3 | Definición de bancada | R | RF-10 y `METODOLOGIA.md` §4: partido según la fuente vigente, Estatuto de la Oposición aparte, índice de Rice |
| 4 | Sin borrador de derecho de petición | P | [Borrador](../derechos-de-peticion/borrador-votaciones-pl477.md) y [`leyes-1755-1431.txt`](evidencia/F0/leyes-1755-1431.txt) existen. Radicarlo: **autor, ya**. Observación menor: indicar que los 10 días se cuentan como hábiles y calcular la fecha límite el día que se radique |
| 5 | Transmisión frente a prensa para totales | R | Nivel `transmision_oficial` solo para totales, con doble captura: `CLAUDE.md` y `METODOLOGIA.md` |

### ADR-0005 — Modelo local

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | No cabe en 8 GB | P | La decisión cambia a `granite4:micro`, con máquina de referencia y umbral. Medición en F7, Claude Code (VM de Hyper-V en el equipo del autor) |
| 2 | Recarga de embeddings | P | e5-small en el MCP. Medición en F7 |
| 3 | Sin umbral de latencia | R | Primer token ≤ 15 s, respuesta completa ≤ 60 s, razonamiento desactivado (Respuesta 3) |
| 4 | El ADR se contradice | P | El título enmendado está **solo en la Respuesta**: el H1 y la Decisión siguen diciendo `qwen3.5:4b` (ver la observación O-1). Conjunto de 30 preguntas: F3 |

### ADR-0006 — Esquemas

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | Dos vocabularios | P | A.2 (primera entrega) y prueba de contrato como primera prueba de F1. Ojo: RF-04 sigue en kebab-case (`aprobado-con-modificaciones`) y la Respuesta fija snake_case; la tabla de A.2 debe corregir RF-04 |
| 2 | `oficial: bool = True` | P | `tipo_fuente` obligatorio en `CLAUDE.md` (comprobado). Cambio de `models.py` con prueba: A.3 (coincide con P-7 del revisor) |
| 3 | Zod → JSON Schema pierde reglas | R | Regla de diseño escrita: sin `.refine` ni `.transform`, `check-*` entre entidades y fixtures en los tres validadores (A.2) |
| 4 | El bloque `fuente` repetido no escala | P | `data/fuentes/<id>.yaml` + `fuente_id`. Umbral ≤ 50 KB gzip por ficha, medido en B.5 |

### ADR-0007 — Proveedor de IA

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | Muestra de 10 y juez no independiente | P | ≥ 30 piezas, juez de otra familia, conjunto de oro. Persona etiquetadora: autor (F3) |
| 2 | Lotes frente a urgencia; tope sin base | P | Estimación en B.2; tope = estimado + 30 %, aprobado por el autor |
| 3 | `prompt_hash` no reproduce | R | Campos de `generado_con` definidos en la Respuesta 3 |
| 4 | Encuadre | R | Métrica de simetría y redacción paralela (Respuesta 4) |

La Respuesta dice que "el texto contradictorio se corrige", pero la Decisión, punto 3, sigue diciendo "se generan los 161 artículos … sobre una muestra de 10" y "20 USD" (ver O-1).

### ADR-0008 — Chat RAG en Docker

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | Telemetría | P | `DISABLE_TELEMETRY` y prueba con salida bloqueada como criterio de RF-19. F7, Claude Code |
| 2 | Descarte sesgado de Open WebUI | R | Se reconoce el error y la decisión vuelve a "propuesto". Comparación ponderada en F7 |
| 3 | MCP solo en modo agente; índice preconstruido | P | Prueba de concepto al inicio de F7 |
| 4 | El chat sin guardias | P | Aviso visible, preguntas cargadas desde distintos lados (F3) y filtro. F7 |
| 5 | Descarga mal sumada | R | Recalculada por perfil (≈5,8–6,8 GB con Ollama; ≈2,7–3,6 GB con llama.cpp) |

### ADR-0009 — Fuentes

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | El dominio es la marca; simetría | R | `METODOLOGIA.md` §1 (estado propio como principal), `POLITICA-EDITORIAL.md` § Fuentes de terceros (regla de simetría) y `CLAUDE.md` (atribución una vez por sección) |
| 2 | Las 48 explicaciones sin guardias | P | Se enlazan, no se copian. **Autor:** confirmar (matiza `FUENTES-DE-DATOS.md`) |
| 3 | Licencias de terceros | R | [`d1-licencia.txt`](evidencia/F0/d1-licencia.txt) (CC BY-SA 4.0), preámbulo de `LICENSE-CONTENT` y `CLAUDE.md` |
| 4 | "Casi en vivo" imposible | P | RNF-15 (comprobado en `RNF.md`) y fusión automática con evidencia. **Autor:** asignar personas y horarios |
| 5 | Degradación silenciosa | P | A.6: prueba de contrato, alerta, umbral del 10 % y `rechazado_segun_tercero` |

### ADR-0010 — Hito F2-mínimo (respuesta a la objeción general 1)

Validado. El hito no depende de los 161 artículos, tiene su propio gate, no rebaja umbrales y está registrado en `CLAUDE.md` (comprobado). Dos observaciones:

- **(a)** El texto del ADR usa la numeración vieja (1.1–1.9) y no lista RF-15b, RF-23, RNF-15 ni RNF-16. El plan v2 ya los cubre con A.7b. Ver O-1.
- **(b)** Decisión sobre H2 del analista (RNF-15):
  - un **simulacro** con marcas de tiempo reales sirve como evidencia de que la cadena captura → PR → despliegue cabe en 60 min, pero **no** marca RNF-15 como ✅;
  - RNF-15 queda ⚠️ en el gate A si no hay sesión real después de publicar, y se mide en la conciliación;
  - "declarar no medible" no equivale a cumplir.

### Objeciones generales

| # | Objeción | Estado | Comprobado en / pendiente |
|---|---|---|---|
| 1 | El calendario contradice la premisa | R | ADR-0010 y plan v2, hito A (comprobados) |
| 2 | Estimaciones sin base | R | Tres puntos en horas, ruta crítica ★ y [`registro-tiempos.md`](../plan/registro-tiempos.md) (comprobados) |
| 3 | Hitos "oficiales" sin respaldo | R | RF-09 (`tipo_fuente` y "según prensa") y `CLAUDE.md` |
| 4 | Cifras del prompt; 161 de un tercero | P | `PROMPT-ERRATAS.md`, enlazado desde `CLAUDE.md` (comprobado); conteo desde el PDF en B.2; Gaceta 1958 frente a 1971 en B.2. **El texto del Decreto 1948 no tiene tarea ni dueño:** se le asigna a **A.5, Claude Code**. Mientras no se lea en fuente oficial, el hito "extraordinarias hasta el 21-dic" se publica como `prensa`/`comunicado_oficial`, nunca como `documento_oficial` |
| 5 | Huecos de verificación; semilla de Croma | P | Procedencia declarada dentro del archivo (comprobado: `"fuente": "… indexado vía API de Croma"`). **Contradicción por resolver en A.3:** ADR-0003 y el plan dicen que el pipeline entra como commit "idéntico a la línea base", y esa línea base incluye `pipeline/data/seed/gaceta_pl477.json`, que viene de Croma. Condición: el commit de línea base **excluye** ese archivo (su hash ya está en la evidencia) hasta que se regenere desde la Imprenta o el autor apruebe Croma. La lista de lo no verificado (A1, C2, B1, B3, C5) está en la respuesta, pero no en la tarea A.4 del plan: agregarla. Claude Code, A.3 y A.4 |
| 6 | 362 filas en D1 | P | B.4, Claude Code. No afecta al hito A (sin directorio) |
| 7 | Requisitos que no se pueden medir o se miden tarde | R | RF-06, RF-09 ("sin fecha"), RNF-03 provisional, RNF-02 con NVDA y TalkBack desde F2-mínimo, RNF-07 en producción: todo comprobado en `RF.md` y `RNF.md` |
| 8 | Ciudadanos por fuera | P | RF-15b, RF-23, RF-24, RNF-15 y RNF-16 (3G lento), comprobados. **Autor:** correo público. Sin él, RF-15b y RF-23 salen ❌ en el gate A |
| 9 | RF-F0-01 y la identidad del repositorio | R | [`repo.txt`](evidencia/F0/repo.txt) y [`verificador-gh-repo.txt`](evidencia/F0/verificador-gh-repo.txt): PUBLIC, MIT, reporte privado activo; enlaces de `SECURITY.md` y `config.yml` coherentes. El User-Agent del pipeline se corrige en A.3 |
| 10 | Faltan reglas en `CLAUDE.md` | R | § Fuentes: jerarquía, referencia, licencias, Ollama, Croma, rectificación, evidencia y erratas (comprobado) |
| 11 | ADR aceptados antes del contradictor | R | Estados actualizados ("propuesto" o "provisional" en 0002, 0003 y 0008), regla en `CLAUDE.md`, y `check-f0.ps1` falla con "decisión reabierta" y con secciones vacías (comprobado en el script) |
| 12 | Evidencia no archivada | R | 22 archivos en `evidencia/F0/`, con cabecera de comando y fecha |
| 13 | Metodología y aviso legal contradicen los ADR | R | `METODOLOGIA.md` §1 (6 niveles, diferencias visibles, terceros como contraste) y `AVISO-LEGAL.md` punto 3 alineados (comprobados) |
| 14 | Falta plantilla de datos de congresistas; responsable | R | `dato-congresista.yml` con etiquetas que existen; `SECURITY.md` con rol responsable y plazo también en vacaciones |

**Totales:** 54 objeciones (40 de ADR y 14 generales). **R = 26 · P = 28 · N = 0.**

## Resultado de la lectura de los términos de Cloudflare

Detalle y citas en [ADR-0002](../adr/0002-hosting.md#lectura-de-términos-de-cloudflare-contradictor-2026-12-17). Resumen:

| Pregunta | Vercel Hobby | Cloudflare (Self-Serve Subscription Agreement, vigente y versión del 15-ene-2027) |
|---|---|---|
| ¿Uso por una empresa en el plan gratuito? | No: *"personal or non-commercial use"* | **Sí.** El preámbulo admite que firme una entidad, y no se encontró ninguna restricción no comercial |
| ¿Entrenamiento de IA con el contenido? | Sí, §3 | **No se encontró.** La licencia sobre el contenido se limita a *"the extent necessary to provide the Services"*; Developer Platform, §5. Matiz: Network Data (incluye las IP de los visitantes) se puede usar para *"improving its Services"* |
| ¿Terminación? | Sin aviso | **Igual:** *"with or without notice for any reason or no reason at all"*; plan gratuito terminable a su discreción y sin responsabilidad; puede cambiar el subdominio `*.pages.dev` o `*.workers.dev` |
| ¿Límites del plan gratuito? | — | Workers static assets: 20 000 archivos por versión y 25 MiB por archivo; peticiones a assets *"free and unlimited"*. Pages: 20 000 archivos, 25 MiB y 500 builds al mes |
| Producto recomendado | — | *"For new static sites and full-stack applications, start with Cloudflare Workers."* |
| Acceptable Use Policy | — | No hay documento aparte (la URL da 404). El uso aceptable está en la §2.7 del contrato, sin conflicto con este proyecto |

**Conclusión:** la condición de la objeción 1 de ADR-0002 está cumplida. Cloudflare resiste las dos cláusulas que descartaron a Vercel. Queda el mismo riesgo de terminación, que **solo** mitiga un dominio propio. La recomendación debe pasar de Pages a **Workers con static assets**, solo assets y sin Workers Caching. El autor ya puede decidir el hosting con esta información.

## Observaciones nuevas (no bloquean)

- **O-1. Las Decisiones de los ADR no reflejan sus Respuestas.**
  - ADR-0003: el H1 y la Decisión 2 dicen "se reemplaza PyMuPDF", y la Respuesta lo deja.
  - ADR-0005: el H1 y la Decisión dicen `qwen3.5:4b`, y la Respuesta pone `granite4:micro`.
  - ADR-0007: la Decisión 3 y 5 dicen "161 artículos … muestra de 10" y "20 USD".
  - ADR-0010: numeración 1.x.

  *Riesgo:* una sesión nueva que lea solo la Decisión implementa lo descartado. *Lo resuelve:* una línea "> Enmendada por la Respuesta: …" al inicio de cada Decisión afectada y el H1 corregido. Claude Code, antes de A.1.
- **O-2. Privacidad y hosting.** El punto 7 de `AVISO-LEGAL.md` debe aclarar que el CDN procesa registros técnicos (IP) según los términos del proveedor. A.7, Claude Code.
- **O-3. La evidencia expone la ruta del usuario local** (M-7 del revisor). El repositorio ya es público. Normalizar desde F1 o que el autor lo acepte por escrito.

## Pendientes para el autor

1. **Hosting** (ADR-0002): decidir con la lectura de términos ya hecha. Recomendación: Workers static assets, cuenta a nombre de la SAS con dos administradores, más el espejo en GitHub Pages.
2. **Dominio propio:** es la única continuidad real ante una terminación o un cambio de subdominio.
3. **Correo público** de reporte y de rectificación (RF-15b, RF-23 y el User-Agent). Bloquea A.7b.
4. **Radicar los dos derechos de petición** (ADR-0004). No bloquea, pero cada día cuenta.
5. **Confirmar** que las 48 explicaciones de la referencia se enlazan y no se copian (ADR-0009, punto 2).
6. **Asignar personas y horarios** para capturar y aprobar el estado durante las sesiones (ADR-0009, punto 4).
7. **Croma:** aprobar su costo y sus términos, o aceptar que la semilla se regenere desde la Imprenta. Mientras tanto, la semilla queda fuera del commit de A.3.
8. Designar a la persona del conjunto de oro (ADR-0007, F3) y aceptar o normalizar las rutas locales en la evidencia (O-3).

## Pendientes para Claude Code (con fase)

| Pendiente | Fase |
|---|---|
| O-1: notas de enmienda en ADR-0003, 0005, 0007 y 0010 | Antes de A.1 |
| ADR-0002: título, Decisión y RNF-14 → Workers static assets | Antes de pedirle la decisión de hosting al autor |
| Prueba de portabilidad en CI | A.1 o A.8 |
| Dueño de Astro citado | A.1 |
| Vocabulario único, incluido RF-04 | A.2 |
| Semilla de Croma excluida del commit de línea base; User-Agent; `tipo_fuente` | A.3 |
| Lista de lo no verificado en A.4 | A.4 |
| Texto del Decreto 1948 | A.5 |
| O-2 | A.7 |
| Ajustes de Cloudflare apagados, con captura; privacidad en producción | A.9 |
| RNF-15 ⚠️ hasta tener una medición real | Gate A |

## Decisión

**APROBADO.**

No queda ninguna objeción **no resuelta**. Las 28 con pendiente tienen fase y dueño: el autor o Claude Code. Ninguna bloquea el cierre de F0. Las que tocan el inicio de F1 (O-1, la semilla de Croma en A.3 y Workers en ADR-0002) quedan como condiciones explícitas de su tarea. La condición del contradictor en ADR-0002 (leer los términos de Cloudflare antes de que el autor decida) está cumplida.

Esta aprobación cubre los ⏳ que el analista dejó al contradictor: RF-F0-02 (`CLAUDE.md`), RF-F0-06 (inventario) y RF-16 (borrador alineado con ADR-0004 y ADR-0009).

**Condición de vigencia:** si el commit de línea base de A.3 incluye la semilla de Croma sin la aprobación del autor, o si se presenta la decisión de hosting sin actualizar ADR-0002 a Workers, el contradictor vetará el gate A.
