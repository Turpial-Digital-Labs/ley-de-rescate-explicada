# Gate F0 — Veredicto del analista de requerimientos

- **Fecha:** 2026-12-17
- **Commit evaluado:** `f1ec0c1` (igual a `origin/main`), más las correcciones menores del analista a `RF.md`, `RNF.md` y la matriz, hechas en este gate.
- **Alcance:** requisitos de F0 (RF-F0-01…11, RF-15 plantilla, RF-16 borrador). `pipeline/` es del autor, está excluido en `.git/info/exclude` y entra en el hito A (ADR-0003); no se evalúa como entregable de F0.
- **Evidencia ejecutada:** [`evidencia/F0/check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt). Contiene dos corridas de `pwsh -NoProfile -File scripts/check-f0.ps1` (antes y después de las correcciones; las dos con 0 fallas y código de salida 0) y las comprobaciones complementarias del analista (remoto, exclusión del pipeline, excepción de licencia, plantillas, columnas de la verificación de hechos e ID duplicados).
- **Matriz:** [`docs/requerimientos/matriz-trazabilidad.md`](../requerimientos/matriz-trazabilidad.md).

## Resumen

| ✅ verificado | ⚠️ parcial | ❌ incumplido | ⏳ pendiente del contradictor |
|---|---|---|---|
| 8 | 2 | 0 | 3 |

## Requisitos de F0

| Req. | Estado | Evidencia | Nota |
|---|---|---|---|
| RF-F0-01 Repositorio público con licencias | ⚠️ | [`repo.txt`](evidencia/F0/repo.txt), [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | Repositorio PUBLIC, MIT detectado, reporte privado de vulnerabilidades activo, `origin/main` = `f1ec0c1`, `LICENSE-CONTENT` es CC BY 4.0. **Falta:** la excepción de datos de terceros, que el criterio pide en `LICENSE-CONTENT` (0 coincidencias); hoy solo está en `README.md:35`. Se resuelve con un `NOTICE` o un preámbulo antes del texto oficial, sin alterarlo. Plazo: antes del commit del gate y, a más tardar, en A.2 |
| RF-F0-02 `CLAUDE.md` | ⏳ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | La parte automática está OK. El criterio se mide con la revisión del contradictor |
| RF-F0-03 Cinco subagentes | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 5/5 con `name`, `description` y `tools` |
| RF-F0-04 Requisitos refinados | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 36 RF y 16 RNF después de las correcciones, 0 filas con columnas faltantes, 0 ID duplicados. Los hallazgos H1–H4 son de planificación y alcance, no de forma |
| RF-F0-05 Hechos de partida re-verificados | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 15/15 filas de la tabla de §1 con valor encontrado, URL, tipo de fuente, fecha y estado. La exactitud del contenido la revisa el contradictor |
| RF-F0-06 Inventario de dependencias | ⏳ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt), [`dependencias-spot-check.txt`](evidencia/F0/dependencias-spot-check.txt) | Los 2 inventarios tienen fecha de consulta y hay una comprobación puntual archivada. El criterio incluye la revisión del contradictor |
| RF-F0-07 ADR con objeción y respuesta | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 10 ADR (mínimo 5) con las dos secciones no vacías y sin "decisión reabierta". Si las respuestas bastan lo decide el contradictor |
| RF-F0-08 Plan F1–F2 con estimado | ⚠️ | [`plan/F1-F2.md`](../plan/F1-F2.md) | Tiene tareas, dependencias, riesgos, estimados de tres puntos y ruta crítica. **Falta:** 9 requisitos asignados a los hitos A o B no tienen tarea ni estimado (H1). Se corrige al iniciar F1, antes de A.1 |
| RF-F0-09 Documentación de comunidad | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 8/8 documentos y 4/4 plantillas (además existe `dato-congresista.yml`) |
| RF-F0-10 Sin código de producto | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 0 archivos versionados en las rutas prohibidas; `pipeline/` excluido localmente. El criterio se reescribió para decir "versionado" en lugar de "existe", que es lo que mide el script |
| RF-F0-11 Evidencia archivada | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | 9 archivos en la primera corrida y 14 en la segunda (≥ 5); cada uno tiene comando o fuente y fecha en la cabecera. El requisito faltaba en `RF.md` y se agregó |
| RF-15 (plantilla) | ✅ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | Campos `articulo`, `version` y `capa`: 3/3 |
| RF-16 (borrador) | ⏳ | [`check-f0-analista.txt`](evidencia/F0/check-f0-analista.txt) | Los documentos existen. La alineación con ADR-0004 y ADR-0009 (objeción 13) la juzga el contradictor |

## Hallazgos

### De fondo (se reportan; no los corrige el analista)

- **H1. El plan v2 no cubre 9 requisitos que ya tienen hito.** Sin tarea ni estimado: RF-13 (glosario, B), RF-15 (enlace general en A y botón por ficha en B), RF-15b (A), RF-17 (subconjunto de `/api/v1/` que "publica F2", sin hito), RF-22 (URL y texto para WhatsApp, B), RF-23 (página de rectificación, A), RF-24 (Correcciones, B), RNF-15 (A) y RNF-16 (A: A.7 pide "sin JS", pero A.8 no incluye `e2e/sin-js` ni `e2e/red-lenta`). Además, ADR-0010 usa la numeración vieja (1.1–1.9) y su lista de requisitos no incluye RF-15b, RF-23, RNF-15 ni RNF-16. Por eso el estimado de A (21/34/57 h) está subestimado. *Acción:* al iniciar F1, agregar las tareas con su estimado o mover requisitos de hito mediante un ADR. En ningún caso se marcan ✅ en el gate A sin evidencia.
- **H2. Puede que RNF-15 (latencia ≤ 60 min) no se pueda verificar en el hito A.** Las extraordinarias terminan el 21-dic y el objetivo de A es 48–72 h después del cierre de F0, así que quizá no haya plenaria con el sitio en producción. También depende de una persona de turno (decisión del autor pendiente, ADR-0009) y de que CI y despliegue quepan en la ventana. *Acción:* el contradictor decide si se acepta un simulacro con marcas de tiempo reales (fuente → captura → PR → despliegue) como evidencia, o si se difiere a la conciliación mediante un ADR. Por ahora se precisó el método de medición (t0/t1, 100 % de los datos de la sesión).
- **H3. Requisitos del hito A que bloquea el autor.** RF-15b y RF-23 necesitan el correo público. Mientras no exista, el único canal es GitHub, que exige cuenta y choca con el principio 4 ("sin cuentas"). RNF-14 pide un despliegue de prueba en dos hostings, y la elección de hosting está reservada al autor. Si estas decisiones no llegan, esos requisitos saldrían ❌ en el gate A. *Acción:* pedir las dos decisiones junto con la de hosting, o diferirlas por ADR antes del gate A.
- **H4. RNF-09 y RNF-12 están escritos solo para TypeScript y pnpm, pero el pipeline Python entra en A.3.** No hay umbral de cobertura para pytest, ni verificación de tipos para Python, ni auditoría de dependencias pip (por ejemplo, `pip-audit`). *Acción:* enmendarlos al iniciar F1, con las herramientas verificadas según la regla de dependencias de `CLAUDE.md`.

### Menores

- **H5. `scripts/check-f0.ps1`** (no es del analista):
  - no verifica `dato-congresista.yml`, la excepción de licencia ni las cabeceras de la evidencia;
  - RF-F0-11 solo cuenta archivos;
  - la salida muestra los acentos mal codificados (página de códigos de la consola).
  
  Se recomienda fijar `[Console]::OutputEncoding` a UTF-8 y agregar esas comprobaciones en la versión de F1 del script.
- **H6.** La excepción de licencia de RF-F0-01 está descrita arriba.

### Correcciones hechas por el analista

- `RF.md`:
  - se agregó **RF-F0-11**, que faltaba aunque el script y las respuestas lo citan;
  - se reescribió el criterio de RF-F0-10 ("versionado", con la exclusión de `pipeline/` según ADR-0003);
  - se agregó la correspondencia de fases con hitos (F2-mínimo = A, F2-completo = B);
  - se precisó la fase de RF-15 (enlace general en A, botón por ficha en B);
  - RF-23 ahora exige una fuente de igual o mayor jerarquía para corregir, para que no contradiga el principio 8 (el voto solo sale de documento oficial);
  - se ordenaron las filas.
- `RNF.md`:
  - se agregó la nota sobre la columna "Desde" frente a los hitos;
  - RNF-15 tiene método t0/t1 medible y depende de los campos de marca de tiempo del esquema (A.2);
  - RNF-16 se mide con LCP (mediana de 3, 3G lento, CPU ×4) y aclara que búsqueda y filtros no son contenido principal, para que no choque con RF-05 ni con RF-06;
  - se ordenaron las filas.
- La matriz tiene la columna "Fase / hito" para todos los requisitos, incluidos RF-15b, RF-23, RF-24, RNF-15 y RNF-16, y marca "sin tarea" donde el plan no los cubre.

No hay ID duplicados. No se encontraron otras contradicciones entre requisitos ni con `CLAUDE.md` después de las aclaraciones anteriores.

## Decisión

**APROBADO.** No hay requisitos ❌. Los dos ⚠️ tienen responsable y plazo: RF-F0-01, antes del commit del gate o en A.2; RF-F0-08, al iniciar F1 y antes de A.1. Los tres ⏳ (RF-F0-02, RF-F0-06 y RF-16 borrador) se resuelven con el veredicto del contradictor. Si el contradictor rechaza alguno, esta aprobación no cubre ese requisito. H1–H4 se convierten en el paso 1 del protocolo de F1 (descomposición del hito A).
