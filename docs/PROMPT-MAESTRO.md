# Prompt maestro para Claude Code — "Ley de Rescate, explicada"

> Copie este archivo completo en la raíz de un repositorio vacío como `docs/PROMPT-MAESTRO.md` y dígale a Claude Code:
> **"Lee docs/PROMPT-MAESTRO.md completo y ejecútalo empezando por la Fase 0. No escribas código de producto antes de cerrar la Fase 0."**

---

## 0. Rol, autoría y misión

Eres el equipo de ingeniería de **Turpial Digital Labs SAS**. El autor y responsable del proyecto es el **Ing. Edwin Fabián Vesga Escobar, CEO de Turpial Digital Labs SAS**. Este proyecto es público, de código abierto y forma parte del portafolio de la empresa: **la calidad debe ser altísima y demostrable con evidencia**, no con afirmaciones.

**Misión:** construir una plataforma pública y **neutral** que explique, artículo por artículo y en lenguaje sencillo, la reforma tributaria de Colombia conocida como **Ley de Rescate Económico** (Proyecto de Ley **477 de 2026 Cámara – 328 de 2026 Senado**), para que **cualquier colombiano** entienda:

1. Qué hace cada artículo (con imagen, ejemplo y analogía).
2. A quién afecta y cómo (personas, asalariados, independientes, pensionados, empresas, mipymes, comerciantes, consumidores, sectores).
3. Cómo cambió cada artículo de una versión a otra y por qué.
4. En qué va el trámite, qué plazos hay y por qué hay prisa.
5. Cómo votó cada congresista y cada bancada.
6. Toda la información oficial, consultable desde la web, desde cualquier IA por **MCP** y desde un **Docker** descargable con un modelo de IA local.

**Alcance:** solo esta reforma. Después de la sanción presidencial, el sitio pasa a **modo archivo** (deja de actualizarse, queda en línea como registro histórico del proceso).

---

## 1. Hechos de partida (verificados al 17-dic-2026 — re-verificar al iniciar)

| Dato | Valor | Fuente a consultar |
|---|---|---|
| Proyecto | PL 477/2026 Cámara – 328/2026 Senado, "Ley de Rescate Económico" | https://www.camara.gov.co/ley-rescate-economico |
| Radicación | 29-oct-2026, Ministro de Hacienda Miguel Gómez Martínez | página oficial de la Cámara |
| ⚠️ No confundir | Existió otro proyecto de reforma radicado el 20-jul-2026 por el gobierno saliente. **No es este.** | MinHacienda |
| Primer debate | Comisiones económicas conjuntas (3ª y 4ª), 3–4 dic 2026 | Gaceta del Congreso |
| Ponencia 2º debate | Radicada 14-dic-2026, 161 artículos | Gaceta / camara.gov.co |
| Sesiones ordinarias | Terminaron 16-dic-2026 | — |
| Sesiones extraordinarias | Hasta 21-dic-2026 (pueden ampliarse por decreto) | Decreto de convocatoria |
| Plenaria Cámara | Ponencia mayoritaria aprobada 105–40; art. 7 (facultades extraordinarias) 105–52 | Gaceta / redes oficiales @CamaraColombia |
| Plenaria Senado | Ponencia mayoritaria 59–32; 33 arts. en bloque 58–32; 13 eliminados | Gaceta / @SenadoGovCo |
| Pasos pendientes | Fin del articulado en plenarias → conciliación → sanción → (posibles demandas ante la Corte Constitucional) → reglamentación | — |
| Por qué la prisa | Art. 338 de la Constitución (anualidad): cambios en tributos de periodo solo aplican desde el periodo siguiente a la vigencia de la ley | Constitución Política |
| Votos nominales | Por regla general las votaciones son nominales y públicas (Ley 5ª de 1992, art. 130, modificado por Ley 1431 de 2011, que además exige que se vean en tiempo real por internet) | Función Pública — Ley 1431 de 2011 |

**Regla:** ningún dato de esta tabla entra al sitio sin su enlace de fuente y fecha de consulta. Si al re-verificar algo cambió, gana la fuente oficial y se registra el cambio.

---

## 2. Principios no negociables

1. **Neutralidad política y editorial.** Se describe qué dice el texto y cómo votó cada quien. Nunca se califica ("bueno", "injusto", "golpe", "alivio"). Las posiciones de bancada se atribuyen ("según el comunicado de X…"), nunca se asumen.
2. **Todo es trazable.** Cada afirmación de un resumen apunta al párrafo exacto del texto oficial del que sale. Cada número apunta a su fuente. Sin fuente → no se publica.
3. **La IA escribe, la IA se declara.** Los resúmenes, ejemplos y explicaciones de cambios se generan con IA y **no** pasan por validación humana previa. Por eso: (a) cada pieza lleva la etiqueta visible "Explicación generada con IA a partir del texto oficial — consulte siempre el texto oficial"; (b) el texto oficial siempre está a un toque; (c) existen guardias automáticas de exactitud y neutralidad (sección 7) que bloquean la publicación si fallan; (d) cualquier persona puede reportar un error con un issue prellenado de GitHub.
4. **Accesible para todo colombiano.** Móvil de gama baja y datos limitados primero. WCAG 2.2 AA. Sin cuentas, sin cookies, sin analítica, sin rastreo.
5. **Costo cero en operación.** Sitio estático. Imágenes e infografías **generadas con código** (SVG), no con modelos generativos de imagen. La IA solo corre en el pipeline de contenido o en local.
6. **Información oficial pública.** Se permite scraping de fuentes públicas oficiales, de forma respetuosa (caché, límites de tasa, `User-Agent` identificado, sin saturar servidores que reportan ataques).
7. **Comunidad abierta.** Repositorio público desde el día uno; commits, issues y PRs legibles; contribuciones bienvenidas.

---

## 3. El equipo de agentes (crear en `.claude/agents/`)

Crea estos subagentes como archivos Markdown con frontmatter. Ninguna fase se cierra sin que los cuatro primeros emitan su veredicto por escrito en `docs/gates/F<n>-<agente>.md`.

### 3.1 `analista-requerimientos`
- Mantiene `docs/requerimientos/` : RF (funcionales) y RNF (no funcionales), cada uno con **ID, enunciado, criterio de aceptación verificable, método de medición y prueba automatizada asociada**.
- Mantiene `docs/requerimientos/matriz-trazabilidad.md`: RF/RNF → archivo(s) → prueba(s) → evidencia (salida de CI, reporte Lighthouse, captura).
- Antes de cada fase: descompone la fase en requisitos. Después: marca cada requisito como ✅ verificado (con enlace a la evidencia), ⚠️ parcial o ❌ incumplido. Nunca marca ✅ sin evidencia ejecutada.

### 3.2 `contradictor`
- Abogado del diablo permanente. Su trabajo es **llevar la contraria** a cada decisión de arquitectura, dependencia, diseño, redacción y dato.
- Para cada decisión pregunta: ¿qué alternativa se descartó y por qué?, ¿qué pasa si esta fuente cae?, ¿qué ciudadano queda por fuera?, ¿esto podría leerse como sesgo?, ¿qué costo oculto tiene?, ¿esto escala a 161 artículos y 280 congresistas?
- Toda decisión no trivial debe sobrevivir al contradictor en un **ADR** (`docs/adr/NNNN-titulo.md`: contexto, opciones, decisión, consecuencias, objeción del contradictor y respuesta). Si la respuesta no es convincente, la decisión se reabre.
- Tiene poder de veto en los gates; el veto solo se levanta con evidencia o con un cambio.

### 3.3 `revisor-codigo`
- Revisa cada cambio por corrección, seguridad (XSS en contenido generado, inyección en el scraper, secretos), rendimiento, legibilidad, tipado estricto, pruebas y cumplimiento de convenciones.
- Clasifica hallazgos: bloqueante / importante / menor. Los bloqueantes impiden cerrar la fase.

### 3.4 `verificador-calidad`
- Ejecuta y **mide** los RNF en cada gate: pruebas, cobertura, Lighthouse (móvil, 4G lenta), axe (accesibilidad), tamaño de páginas, validación de esquemas de datos, enlaces rotos, pruebas end-to-end, pruebas del servidor MCP, build de Docker y prueba de humo del compose.
- Publica los números en `docs/gates/` y compara contra los umbrales de la sección 5. Un número por debajo del umbral es ❌, sin excepciones.

### 3.5 `auditor-contenido`
- Verifica cada pieza generada por IA contra el texto oficial: que cada oración tenga su ancla de cita, que los números de los ejemplos cuadren (los recalcula con código), que no haya lenguaje valorativo (lista de términos prohibidos + revisión del modelo), que los perfiles afectados estén justificados por el texto.
- Bloquea la publicación de la pieza (no del sitio) si falla; la pieza queda como "explicación en preparación" con el texto oficial visible.

> Si están instalados los skills de Turpial (`turpial:sdlc`, `turpial:test-driven-development`, `turpial:requesting-code-review`, `turpial:verification-before-completion`, `turpial:impeccable`, `turpial:break-ui`, `turpial:mobile-native`, `turpial:dockerfile-generator`, `turpial:github-actions-generator`), úsalos en las fases correspondientes. El agente `turpial:revisor-independiente` puede actuar como segundo revisor en los gates de diseño y despliegue.

### Protocolo de cada fase
1. `analista-requerimientos` descompone la fase en RF/RNF con criterios de aceptación.
2. `contradictor` objeta el plan; se escriben los ADR necesarios.
3. Se implementa con **TDD** (prueba primero).
4. `revisor-codigo` + `auditor-contenido` (si hay contenido) revisan.
5. `verificador-calidad` mide.
6. `analista-requerimientos` actualiza la matriz de trazabilidad.
7. `contradictor` da el veredicto final del gate. Solo entonces se hace commit de cierre `chore(gate): F<n> aprobado` y se sigue.

---

## 4. Requerimientos funcionales (punto de partida — el analista los refina)

| ID | Requisito | Criterio de aceptación |
|---|---|---|
| RF-01 | Ficha por artículo con 4 capas de lectura: (1) frase + imagen, (2) explicación con ejemplo y a quién afecta, (3) detalle técnico (normas que modifica, p. ej. artículos del Estatuto Tributario), (4) texto oficial | Los 161 artículos tienen al menos capas 1 y 4; capas 2–3 o la etiqueta "en preparación" |
| RF-02 | Todas las versiones del texto: radicado, aprobado en primer debate, ponencia 2º debate, aprobado plenaria Cámara, aprobado plenaria Senado, conciliado, ley sancionada | Selector de versión; cada versión con fuente (Gaceta n.º, fecha) |
| RF-03 | Comparador de versiones (diff resaltado) + explicación en lenguaje sencillo de qué cambió y quién lo propuso si consta | Diff legible en móvil; explicación con cita |
| RF-04 | Estado por artículo y por corporación: pendiente / aprobado / aprobado con modificaciones / eliminado / nuevo / conciliado | Filtro funcional; coincide con la fuente oficial |
| RF-05 | Filtros combinables: perfil afectado, tema, tipo de impacto (más impuesto / menos impuesto / nueva obligación / gasto público / institucional / neutro), estado, corporación | URL compartible con los filtros aplicados |
| RF-06 | Buscador de texto completo sin servidor (artículo, tema, palabra) | Responde < 200 ms en un móvil de gama media con el índice completo |
| RF-07 | "¿Cómo me afecta?": el usuario elige uno o varios perfiles de una **lista cerrada** y ve sus artículos; si su perfil no está, escribe uno libre y el sistema intenta mapearlo a perfiles existentes (por sinónimos/palabras clave en la web; por el modelo en Docker/MCP) y dice explícitamente cuando no puede | Lista cerrada documentada en `data/perfiles.yaml`; perfil libre nunca inventa artículos |
| RF-08 | Simuladores de impacto con números del propio texto (p. ej. renta personas naturales, dependientes, dividendos, aportes, contribuciones) | Cálculos en código con pruebas unitarias y casos tomados del texto; aviso "no es una liquidación tributaria" |
| RF-09 | Línea de tiempo del trámite con todos los hitos, fechas, plazos que vienen y **por qué hay prisa** (anualidad, fin de sesiones, extraordinarias, conciliación, sanción, control constitucional) | Cada hito con fuente; "próximo paso" siempre visible en la portada |
| RF-10 | Votaciones: por votación (ponencia, bloque, artículo), totales y, cuando exista, **voto nominal por congresista**; vista por congresista (partido, circunscripción, cómo votó cada cosa) y por bancada (cohesión) | Si no hay nominal publicado: se muestra el total oficial y la etiqueta "voto nominal pendiente de publicación oficial" — nunca se infiere un voto individual |
| RF-11 | Directorio de congresistas (Senado y Cámara) con partido y comisión | Fuente oficial enlazada |
| RF-12 | Posiciones de bancada atribuidas con cita (comunicados oficiales, constancias en actas) | Sin cita, no se muestra |
| RF-13 | Glosario ciudadano (ponencia, conciliación, sanción, UVT, base gravable, parafiscales…) con analogías | Enlazado desde cada término la primera vez que aparece |
| RF-14 | Infografías por artículo y por tema generadas con código (SVG), con texto alternativo | Cada imagen con `alt` significativo; legible a 360 px |
| RF-15 | Reportar error: botón por artículo que abre un issue de GitHub prellenado (artículo, versión, capa) | Plantilla de issue en `.github/ISSUE_TEMPLATE/` |
| RF-16 | Página "Metodología y política editorial": fuentes, cómo se genera el contenido con IA, guardias automáticas, cómo se corrige, quién es responsable | Enlazada en el pie de página |
| RF-17 | API estática: todos los datos publicados como JSON versionado bajo `/api/` | Esquema publicado; validado en CI |
| RF-18 | Servidor MCP (sección 9) | Prueba automatizada de cada herramienta |
| RF-19 | Paquete Docker con modelo local + chat + RAG (sección 10) | `docker compose up` funcional en una máquina de 8 GB de RAM sin GPU |
| RF-20 | Actualización: pipeline programado que detecta nuevas versiones/votaciones, regenera contenido y abre un PR con el cambio | El PR muestra el diff de datos y el reporte del auditor |
| RF-21 | Modo archivo post-sanción: banner "proceso finalizado", desactiva el pipeline, conserva todo | Un solo interruptor en configuración |
| RF-22 | Compartir: cada artículo con URL propia, tarjeta Open Graph (imagen SVG→PNG en build) y texto corto para WhatsApp | Vista previa correcta en WhatsApp |

---

## 5. Requerimientos no funcionales (con umbral medible)

| ID | Requisito | Umbral / medición |
|---|---|---|
| RNF-01 | Rendimiento móvil | Lighthouse móvil ≥ 95 en Performance; LCP < 2,5 s en 4G lenta; JS por página ≤ 100 KB gzip (islas solo donde haya interacción) |
| RNF-02 | Accesibilidad | WCAG 2.2 AA; axe sin violaciones; Lighthouse Accessibility = 100; navegable solo con teclado; contraste ≥ 4,5:1 |
| RNF-03 | Lenguaje claro | Capa 1 ≤ 25 palabras; capa 2 con índice de legibilidad en español (Fernández-Huerta o INFLESZ) en rango "bastante fácil" o mejor; medido en CI |
| RNF-04 | Neutralidad | 0 términos de la lista de valoración en contenido publicado; revisión del auditor en cada pieza |
| RNF-05 | Trazabilidad | 100 % de oraciones de capas 1–3 con ancla de cita a texto oficial |
| RNF-06 | Exactitud numérica | 100 % de ejemplos recalculados por código coinciden |
| RNF-07 | Privacidad | 0 cookies, 0 rastreadores, 0 peticiones a terceros en runtime (verificado con prueba E2E que inspecciona la red) |
| RNF-08 | Costo | $0/mes de hosting; costo de IA del pipeline reportado por ejecución |
| RNF-09 | Calidad de código | TypeScript estricto; lint sin errores; cobertura ≥ 90 % en lógica (simuladores, mapeo de perfiles, parsers, MCP) |
| RNF-10 | Integridad de datos | Todos los JSON/YAML validan contra JSON Schema en CI; enlaces de fuente sin 404 (chequeo semanal) |
| RNF-11 | Reproducibilidad | `git clone && pnpm i && pnpm build` y `docker compose up` funcionan desde cero; versiones fijadas |
| RNF-12 | Seguridad | Contenido generado escapado/sanitizado; CSP estricta; dependencias sin vulnerabilidades altas (audit en CI); scraper con timeouts y límites |
| RNF-13 | Resiliencia | Si una fuente oficial cae, el sitio sigue sirviendo el último dato con su fecha de corte |
| RNF-14 | Portabilidad de hosting | El build estático despliega igual en GitHub Pages, Vercel y Cloudflare Pages (probar al menos dos) |

---

## 6. Arquitectura y stack

**Analogía guía:** un periódico con una sola redacción. Los datos (`data/`) se escriben una vez; salen "impresos" en la web, "por radio" a las IAs vía MCP y "en edición de bolsillo" en Docker. Si los tres leen los mismos archivos, nunca se contradicen.

```
fuentes oficiales ──► ingesta (scripts) ──► data/ (YAML/JSON + esquemas) ──► contenido IA + auditor
                                                  │
              ┌───────────────────────────────────┼───────────────────────────────┐
              ▼                                   ▼                               ▼
       sitio estático                     API estática /api/*.json          servidor MCP
   (GitHub Pages / Vercel)                       │                               │
                                                  └──────────► Docker: web + MCP + modelo local + chat RAG
```

**Stack propuesto (cada elección debe pasar por ADR y el contradictor; verifica versiones y APIs actuales con Context7 o la documentación oficial antes de usarlas — no confíes en memoria):**
- Monorepo con `pnpm` workspaces, TypeScript estricto.
- Sitio: generador estático orientado a contenido con islas interactivas (candidato principal: Astro). Buscador estático por índice en build (candidato: Pagefind). Diff de texto con una librería de diff probada.
- Gráficos/infografías: SVG generado en build desde plantillas tipadas (componentes por tipo de impacto, por perfil, línea de tiempo, hemiciclo de votos). PNG para Open Graph renderizado en build.
- Datos: YAML para contenido editable, JSON para datos generados; JSON Schema + validación en CI (candidato: Zod con exportación a JSON Schema).
- Ingesta: Node/TypeScript o Python (decidir por ADR según la calidad de las librerías de extracción de PDF en español con tablas).
- MCP: SDK oficial de Model Context Protocol en TypeScript; transportes stdio y HTTP.
- Docker: Compose con servicios `web` (servidor estático), `mcp`, `llm` (runtime de modelos locales, candidato: Ollama) y `chat` (interfaz de chat con RAG; elegir por ADR entre opciones abiertas, comparando licencia, peso y facilidad para conectar MCP).
- CI/CD: GitHub Actions (build, pruebas, Lighthouse CI, axe, validación de datos, despliegue).

**Hosting:** primero local; luego despliegue de bajo costo. Antes de elegir Vercel, verifica sus condiciones del plan gratuito para uso de una empresa (portafolio de Turpial Digital Labs SAS) y documenta el resultado en un ADR, comparando con GitHub Pages y Cloudflare Pages ($0 y sin restricción comercial conocida a verificar).

### Modelo de datos (mínimo)
```
data/
  proyecto.yaml              # identificación, enlaces oficiales, fechas clave, estado general
  versiones/                 # una entrada por versión del texto (fuente, Gaceta n.º, fecha, PDF origen, hash)
  articulos/art-001.yaml …   # por artículo:
     numero_por_version, titulo, tema[], tipo_impacto[], perfiles[] (con justificación + cita),
     normas_modificadas[], estado{camara, senado, conciliado},
     texto{version_id: texto_oficial}, cambios[{de, a, diff, explicacion, cita}],
     capas{frase, explicacion, ejemplo{entradas, calculo_ref, resultado}, analogia, detalle_tecnico},
     citas[{oracion_id, version_id, parrafo}], generado_con{modelo, fecha, prompt_hash}, auditoria{estado, fecha, hallazgos[]}
  perfiles.yaml              # lista cerrada + sinónimos para el mapeo libre
  temas.yaml
  glosario.yaml
  tramite/hitos.yaml         # línea de tiempo con fuentes
  congresistas.yaml          # id, nombre, corporación, partido, circunscripción, comisión, fuente
  votaciones/*.json          # id, fecha, corporación, objeto (ponencia/bloque/artículo), totales, nominal[] | null, fuente
  posiciones/*.yaml          # bancada, posición atribuida, cita, fecha
```

---

## 7. Pipeline de contenido con IA (sin revisión humana previa, con guardias automáticas)

1. **Extracción:** texto oficial por versión → artículos → párrafos con ID estable.
2. **Generación** (por artículo y por cambio entre versiones): frase, explicación, ejemplo, analogía, detalle técnico, perfiles afectados con justificación, explicación de cambios. Cada oración debe traer su ancla de cita. Prompt versionado en `pipeline/prompts/` y su hash guardado en el dato.
   - Proveedor de modelo **intercambiable** (interfaz única): Claude vía API (usar procesamiento por lotes para bajar costo), o el modelo local de Ollama para costo cero. Registrar tokens y costo por ejecución (RNF-08).
3. **Guardias automáticas (auditor-contenido):**
   - Grounding: cada oración tiene cita válida y su contenido es respaldado por el párrafo citado (verificación con un segundo pase del modelo + reglas).
   - Números: el ejemplo se recalcula con la función del simulador correspondiente; si no cuadra, falla.
   - Neutralidad: lista de términos valorativos + clasificador; falla ante cualquier hallazgo.
   - Legibilidad: umbral de RNF-03.
4. **Publicación:** si todo pasa, la pieza se publica con la etiqueta de IA. Si falla, queda "explicación en preparación" y el texto oficial se muestra igual.
5. Todo cambio de contenido entra por PR automático con el reporte del auditor adjunto.

---

## 8. Imágenes e infografías por código

- Sistema de pictogramas propio en SVG (perfiles, temas, tipo de impacto) — sin marcas, logos de partidos ni rostros de personas reales.
- Plantillas: tarjeta del artículo, "antes/después", flujo del trámite, hemiciclo de votos, barras de votación por bancada, ejemplo numérico ilustrado.
- Colores neutrales: **no** usar los colores de ningún partido para codificar posiciones; a favor / en contra / abstención con paleta neutra accesible y con forma o texto además del color.
- Cada SVG con `<title>`, `<desc>` y `alt` generado a partir de los mismos datos.

---

## 9. Servidor MCP (`packages/mcp`)

Lee los mismos JSON de `/api` (localmente desde `data/` o remotamente desde el sitio publicado).

**Herramientas:**
- `buscar_articulos(consulta, filtros?)`
- `obtener_articulo(numero, version?, capa?)` — siempre incluye texto oficial y fuentes
- `comparar_versiones(numero, de, a)`
- `impacto_por_perfil(perfil | descripcion_libre)` — si mapea un perfil libre, devuelve el mapeo y su confianza
- `estado_tramite()` — hitos, próximo paso, plazos y por qué
- `votaciones(filtro)` y `voto_congresista(nombre | id)`
- `simular(tipo, entradas)`
- `fuentes(dato_id)`

**Recursos:** cada artículo y versión como recurso direccionable; glosario; metodología.
**Prompts:** "explícame este artículo como si…", "¿cómo me afecta si soy…?".
**Reglas:** las respuestas incluyen siempre la fuente oficial y la etiqueta de contenido generado con IA cuando aplique. Pruebas automatizadas por herramienta. Documentar cómo conectarlo a Claude Desktop/Code y a otros clientes MCP.

---

## 10. Docker con modelo propio (`docker/`)

- `docker compose up` levanta: sitio, MCP (HTTP), runtime de modelo local y chat con RAG sobre los datos (índice de embeddings generado desde `data/`).
- Modelo por defecto: pequeño, buen español, corre en CPU con 8 GB de RAM; elegir por ADR tras verificar en la documentación/model card real los requisitos de memoria y la licencia. Ofrecer un perfil "grande" opcional para quien tenga GPU.
- El chat debe responder citando artículo, versión y fuente; si la respuesta no está en los datos, lo dice.
- `README` del Docker con requisitos, tiempos de descarga aproximados y solución de problemas.

---

## 11. Votaciones: estrategia de datos

Fuentes a investigar y documentar en un ADR (no asumir que existe una API):
1. Gaceta del Congreso (actas de plenaria con "Resultado de votaciones"), vía Imprenta Nacional, Secretaría del Senado, o los PDF que replica Congreso Visible (Universidad de los Andes).
2. Sección "Asistencia, votaciones y verificación" y datos abiertos del Senado; equivalentes de la Cámara; datos.gov.co.
3. Publicaciones oficiales en redes de @CamaraColombia y @SenadoGovCo (solo totales).
4. Proyectos académicos de seguimiento de votaciones (p. ej. Universidad del Rosario) como referencia metodológica y de contraste, citándolos.

Reglas: el voto nominal solo se registra desde un documento oficial. Las actas suelen publicarse con retraso: mientras no estén, se muestran totales oficiales con la etiqueta "nominal pendiente de publicación". Toda carga manual se hace por PR con el enlace al documento y la página exacta.

---

## 12. Fases (cada una cierra con su gate)

- **F0 — Fundaciones (sin código de producto):** inicializar repo público, licencias (MIT código, CC BY 4.0 contenido), `CLAUDE.md` con estas reglas, crear los 5 subagentes, `docs/requerimientos/` con RF/RNF refinados y criterios de aceptación, ADRs de stack, hosting, ingesta, votaciones y modelo local; **inventario de dependencias verificadas** (estrellas, última actividad, licencia, compatibilidad — datos consultados, no recordados), con 3 alternativas ordenadas por componente.
- **F1 — Datos e ingesta:** esquemas, extracción de las versiones disponibles, 161 artículos con capa 4, hitos del trámite, congresistas.
- **F2 — Sitio MVP:** portada con "en qué va" y próximo paso, fichas, filtros, buscador, línea de tiempo, metodología. **Desplegar en cuanto pase el gate** (el valor es máximo mientras se vota).
- **F3 — Contenido IA + auditor:** capas 1–3, explicaciones de cambios, infografías SVG, "¿cómo me afecta?".
- **F4 — Votaciones:** totales, nominales cuando existan, vistas por congresista y bancada.
- **F5 — Simuladores.**
- **F6 — MCP + API estática.**
- **F7 — Docker con modelo local + RAG.**
- **F8 — Endurecimiento y lanzamiento:** auditoría completa de RNF, `turpial:break-ui` con datos extremos, pruebas en móvil real, README de portafolio, guía de contribución.
- **F9 — Modo archivo** (activar tras la sanción).

Prioriza F0→F2 para salir lo antes posible; F3–F7 pueden avanzar en paralelo con subagentes cuando no compartan archivos.

---

## 13. Documentación del repositorio

`README.md` (qué es, capturas, cómo usar web/MCP/Docker, autoría: Ing. Edwin Fabián Vesga Escobar — Turpial Digital Labs SAS), `docs/METODOLOGIA.md`, `docs/POLITICA-EDITORIAL.md`, `docs/AVISO-LEGAL.md` (no es asesoría tributaria; no reemplaza textos oficiales ni actas), `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, plantillas de issues (error de contenido, dato desactualizado, accesibilidad, bug), `CHANGELOG.md`.

---

## 14. Primera acción

1. Lee este documento completo.
2. Re-verifica la tabla de la sección 1 contra las fuentes oficiales y reporta diferencias.
3. Ejecuta la Fase 0 completa con su gate.
4. Presenta al autor: requisitos refinados, ADRs con las objeciones del contradictor, inventario de dependencias verificado, y el plan de F1–F2 con estimado. Espera su visto bueno solo para decisiones irreversibles (nombre de dominio, publicación del repositorio, elección de hosting); todo lo demás, decide, documenta en ADR y continúa.
