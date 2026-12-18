# F0 — Objeciones generales del contradictor

- **Fecha:** 2026-12-17
- **Alcance:** objeciones que no corresponden a ningún ADR en particular: requisitos, verificación de hechos, plan F1–F2, `CLAUDE.md`, documentos de comunidad y proceso.
- **Estado:** abiertas. Este archivo **no** es el veredicto del gate. El veredicto va en `F0-contradictor.md`, después de leer los de los demás agentes.
- **Formato:** cada objeción trae el riesgo y lo que la resolvería (evidencia o cambio).

## Plan F1–F2

1. **El calendario contradice la premisa del plan.** El plan dice que el valor es máximo "mientras se vota", y las extraordinarias van hasta el 21-dic. Pero su propio estimado suma F1 ≈ 4,5–5 días + F2 ≈ 3,5 días = **8–8,5 días de trabajo efectivo**. Si se empezara el 18-dic sin perder un solo día, y sin contar el 24, el 25 ni el 31, la publicación caería hacia el 29-dic: después de las plenarias y quizá después de la conciliación. La "versión mínima de F2" aparece solo como plan de contingencia y depende de que se cumpla primero toda F1.
   - *Riesgo:* el sitio sale cuando ya pasó lo que, según el propio plan, le da valor.
   - *Lo resuelve:* un hito "F2-mínimo" con fecha objetivo en 48–72 h que no dependa de extraer los 161 artículos: portada con "en qué va", línea de tiempo con fuentes, totales de votación con su tipo de fuente, estado por artículo (propio o de la referencia, atribuido) y enlaces a los PDF oficiales. Ese hito necesita su propio gate de alcance reducido (registrado en un ADR de proceso, porque toca el protocolo). Las fichas por artículo entran después.

2. **Las estimaciones no tienen base, y las más inciertas son las más optimistas.** "Días de trabajo efectivo de Claude Code" no es una unidad de calendario. Las estimaciones no incluyen los cinco veredictos por gate, las rondas de corrección ni las esperas por el autor. Las tareas con más incertidumbre tienen las cifras más bajas: 1.4 y 1.6 (PDF quizá escaneados, conteo de 161 sin confirmar, alineación entre versiones) suman 1,5–2 días, y 2.1 (seis plantillas accesibles y medidas) tiene 1 día.
   - *Riesgo:* prometerle al autor fechas que no se van a cumplir y tomar decisiones de alcance tarde.
   - *Lo resuelve:* rangos de tres puntos (optimista, probable y pesimista) por tarea; la ruta crítica marcada; y, en F1, el registro del tiempo real frente al estimado de cada tarea para recalibrar F2.

3. **La tarea 1.7 promete hitos "de fuente oficial" que la verificación no respalda.** El plan dice que cada hito sale de una fuente oficial según `F0-hechos-de-partida.md`. Pero esa misma verificación marca solo con prensa el 105–52 del art. 7, el 59–32 de la ponencia en el Senado, los 13 eliminados y la fecha de radicación del 14-dic (que la prensa describe como "firmada").
   - *Riesgo:* hitos que se publican como oficiales sin serlo.
   - *Lo resuelve:* `hitos.yaml` con `tipo_fuente` obligatorio (ver ADR-0006, objeción 2) y la regla de que un hito sin fuente oficial se muestra con la etiqueta "según prensa".

## Verificación de hechos y fuentes

4. **El documento rector sigue con cifras sin calificar, y "161" sale de un tercero.** `PROMPT-MAESTRO.md` §1 conserva 58–32 (la nota oficial dice 58–38), 105–52, 59–32 y "13 eliminados" sin la etiqueta "según prensa". Los 161 artículos vienen de la plataforma de referencia (`currentCount`) y de la prensa, y no se confirmaron en el PDF oficial. Aun así, el número ya está fijo en RF-01, en la tarea 1.6 y en el comando del pipeline (`--esperados 161`). La discrepancia de la Gaceta 1958 frente a la 1971 sigue sin resolver, y el texto del Decreto 1948 de 2026 no se encontró: solo hay notas de prensa.
   - *Riesgo:* que cualquier agente que lea el prompt reproduzca esas cifras como hechos, y que el conteo esperado valide contra un dato de terceros.
   - *Lo resuelve:* el prompt es del autor, así que no se edita; se agrega un anexo de erratas que lo enmiende, enlazado desde `CLAUDE.md`. El conteo esperado se toma del PDF oficial en la tarea 1.6 y no se escribe a mano. Hay que conseguir el texto del decreto (Diario Oficial o Presidencia) y resolver la Gaceta 1958 abriendo el PDF.

5. **Hay huecos de verificación, y la semilla de Croma ya entró al pipeline sin aprobación.** Quedan sin re-verificar la API de WordPress de la Cámara (A1), el precedente de La Silla Vacía (C2), los totales en X (B1), las funciones de "Mi Senado" y la API de Congreso Visible. Además, A3 (Croma) está "fuera hasta que el autor apruebe su costo y términos", pero `pipeline/data/seed/gaceta_pl477.json` viene de Croma (así lo dice `F0-hechos-de-partida.md`) y ya está dentro del pipeline.
   - *Riesgo:* depender de un proveedor comercial con términos sin leer y contradecir el ADR-0009.
   - *Lo resuelve:* regenerar la semilla desde la Imprenta Nacional, o declarar la procedencia Croma dentro del archivo y pedirle la aprobación al autor; y una lista explícita de lo que no se verificó, con dueño y fecha.

6. **Las cifras de congresistas no cuadran y nadie lo señaló.** El proyecto habla de unos 280 congresistas, pero D1 (`5pt5-nxdp`, "REPRESENTANTES PERIODO 2026-2027") tiene **362 filas**, muchas más que las curules de la Cámara.
   - *Riesgo:* duplicados, suplentes o filas de otro periodo dentro del directorio (RF-11), y votos nominales mal atribuidos cuando se crucen nombres en F4.
   - *Lo resuelve:* explicar con los datos, antes de la tarea 1.9, qué son las 362 filas (duplicados, suplentes, retiros), y fijar el conteo esperado por corporación con una fuente oficial.

## Requisitos

7. **Hay requisitos que no se pueden medir o que se miden tarde.**
   - RF-06: "< 200 ms" sin separar la red de la CPU (ver ADR-0001, objeción 1).
   - RF-09: el "próximo paso = primer hito futuro" supone fechas que el trámite no tiene (la fecha de la conciliación no se conoce). Falta el estado "sin fecha".
   - RNF-03: Fernández-Huerta ≥ 70 en texto tributario, sin línea base. Si es inalcanzable, todo queda "en preparación" para siempre.
   - RNF-02: la revisión con lector de pantalla está en F8, pero el sitio se publica en F2. Las personas ciegas usarán el sitio desde F2.
   - RNF-07: se mide solo contra el build local (ver ADR-0002, objeción 2).
   - *Riesgo:* criterios que se aprueban por ambigüedad o que no protegen a quien dicen proteger.
   - *Lo resuelve:* reescribir RF-06 y RF-09; medir el índice de legibilidad sobre 10 explicaciones de muestra antes de fijar el umbral de RNF-03; adelantar a F2 una revisión mínima con NVDA y con TalkBack; extender RNF-07 a producción.

8. **Faltan requisitos para ciudadanos que hoy quedan por fuera.**
   - **Sin cuenta de GitHub no se puede reportar un error.** RF-15 lleva a `issues/new`, que exige iniciar sesión, y el principio 4 dice "sin cuentas". La mayoría de los ciudadanos, y los congresistas afectados por un dato, no tienen cuenta.
   - **No hay derecho de rectificación** para las personas nombradas (votos, partido, impedimentos), ni un plazo de respuesta.
   - **No hay un registro público de correcciones visible en el sitio.** `CLAUDE.md` dice "el cambio se registra", pero solo queda en el historial de Git, que un ciudadano no consulta.
   - **No hay un RNF de latencia** de actualización (ver ADR-0009, objeción 4).
   - **No hay requisito de funcionamiento sin JavaScript** del contenido principal, ni una prueba de peso con redes peores que la 4G lenta: con 250 kbps, la ficha de 300 KB tarda unos 10 s.
   - *Riesgo:* las personas con menos recursos y las personas nombradas son justo las que no tienen cómo corregir.
   - *Lo resuelve:* agregar un RF de canal de reporte sin cuenta (por ejemplo, un correo publicado o un formulario estático que abre el cliente de correo); un RF de rectificación con plazo; un RF de página "Correcciones" generada desde los commits `data:` y `content:`; un RNF de latencia; un RNF de "contenido principal legible sin JS"; y la medición de la ficha a 2G/3G.

9. **RF-F0-01 exige algo que `CLAUDE.md` reserva al autor, y la identidad del repositorio no está confirmada.** RF-F0-01 pide un repositorio público, pero publicar repositorios es una decisión reservada al autor. Por tanto, el gate F0 no puede cerrarse solo. Además hay tres nombres distintos: `Turpial-Digital-Labs/ley-de-rescate-explicada` (en `SECURITY.md` y en `config.yml` de las plantillas), `turpial-digital-labs` (en el `User-Agent` del pipeline) y la carpeta local `veedueriapp_reforma`. Los enlaces de seguridad apuntan a un repositorio cuya existencia no se ha comprobado.
   - *Riesgo:* un gate bloqueado por una dependencia no declarada y enlaces de seguridad rotos el día de la publicación.
   - *Lo resuelve:* dividir RF-F0-01 en "listo para publicar" (F0) y "publicado" (acción del autor); confirmar la organización y el nombre con `gh api` y unificarlos en todos los archivos.

## `CLAUDE.md` y proceso

10. **`CLAUDE.md` no recoge las reglas que más riesgo tienen.** No incluye las decisiones del anexo: referencia con `oficial: false`, texto de atribución, como mucho 1 petición por minuto, Ollama por defecto. "Gana la fuente oficial" no distingue el acta del comunicado de prensa (ver ADR-0004, objeción 1). Tampoco hay reglas sobre licencias de datos de terceros (ver ADR-0009, objeción 3) ni sobre rectificación.
    - *Riesgo:* una sesión nueva de Claude Code que solo lea `CLAUDE.md` viola reglas que ya se decidieron.
    - *Lo resuelve:* una sección "Fuentes" en `CLAUDE.md` con la jerarquía de tipos de fuente, las reglas de la referencia y la regla de licencias de terceros.

11. **Los ADR se marcaron "aceptado" antes de pasar por el contradictor, y el chequeo automático no lo detecta.** Siete de los nueve ADR dicen "aceptado" con la objeción y la respuesta vacías. Eso invierte el protocolo: según `CLAUDE.md`, toda decisión no trivial debe sobrevivir al contradictor. `scripts/check-f0.ps1` (RF-F0-07) solo comprueba que esas secciones no estén vacías: un ADR con "Respuesta insuficiente — decisión reabierta" pasaría el chequeo.
    - *Riesgo:* un gate que aprueba por formato y no por contenido.
    - *Lo resuelve:* estado "propuesto" hasta que haya respuesta; que `check-f0.ps1` falle si una respuesta contiene "decisión reabierta" o si un ADR dice "aceptado" sin respuesta.

12. **La evidencia ejecutada no se guarda.** Ninguna de las salidas que se citan como evidencia (`pytest -q`, `pip install`, las consultas `gh api`/`npm view`, los `curl` a Socrata y a la referencia) quedó archivada; solo están descritas en prosa. La regla de `CLAUDE.md` ("ningún requisito se marca ✅ sin evidencia ejecutada enlazada") no se puede auditar después.
    - *Riesgo:* que el gate apruebe sobre afirmaciones.
    - *Lo resuelve:* una carpeta `docs/gates/evidencia/F0/` con las salidas en crudo y su fecha; los ADR y la matriz enlazan a esos archivos.

## Documentos de comunidad

13. **La metodología y el aviso legal contradicen los ADR.** `METODOLOGIA.md` §1 dice "Solo fuentes oficiales para datos y votos… las no oficiales solo como contraste", pero el ADR-0009 muestra el estado de la referencia como dato (no solo como contraste) y el ADR-0004 publica totales "según prensa". La metodología ni siquiera menciona la referencia. `AVISO-LEGAL.md` punto 3 dice "Los resultados de votación se toman de documentos oficiales", y habrá cifras etiquetadas como de prensa.
    - *Riesgo:* el documento que el ciudadano lee para confiar describe un proyecto distinto del que se construye.
    - *Lo resuelve:* alinear los dos textos con los ADR-0004 y 0009: niveles de fuente, la referencia atribuida y el tratamiento de las diferencias.

14. **Las plantillas de issue no cubren el error más grave.** No hay una plantilla para "voto, partido o dato de un congresista incorrecto", que es el error con más riesgo legal y reputacional porque afecta a una persona real. `SECURITY.md` promete respuesta en 5 días hábiles sin nombrar a un responsable ni prever una cobertura en vacaciones. Lo que sí está bien resuelto: el código de conducta es una adaptación del Contributor Covenant 2.1 con su atribución.
    - *Riesgo:* el reporte más delicado llega por un canal genérico y sin prioridad.
    - *Lo resuelve:* una plantilla `dato-congresista.yml` con prioridad alta y una etiqueta propia; una persona responsable (rol, no nombre) con un plazo de respuesta para seguridad y para rectificaciones.
