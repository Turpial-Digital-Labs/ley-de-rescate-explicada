# Fuentes de datos — Ley de Rescate Económico (PL 477/2026 C – 328/2026 S)

> Investigación verificada el **17-dic-2026, 21:15–21:45 (hora Colombia)** inspeccionando en navegador las peticiones de red, el código y las respuestas reales de cada fuente.
> Guardar en el repo como `docs/FUENTES-DE-DATOS.md`. Claude Code debe **re-verificar cada fuente en la Fase 0** y registrar cualquier cambio en un ADR.

---

## 1. Cómo funciona la plataforma de referencia (duvaliertributaria.pages.dev)

**Conclusión: no consume ninguna API oficial.** Es una hoja de Google Sheets llenada a mano por un equipo de seguimiento, servida a través de Cloudflare.

| Hallazgo | Evidencia |
|---|---|
| Hosting | Cloudflare Pages + Pages Functions (`server: cloudflare`, `cf-cache-status`) |
| Origen del código | Nació como **Google Apps Script** (web app sobre Google Sheets). Al migrarlo a Cloudflare dejaron un "shim" que imita `google.script.run` y redirige a `/api/data` y `/api/article`. Mensaje en el código: *"Consultando el artículo en Google Sheets…"* |
| Endpoint 1 | `GET /api/data` → JSON ~615 KB, caché de borde 30 s (`cache-control: public, max-age=30`). `loadedAt` cambia en cada recarga → la función lee la hoja en vivo |
| Endpoint 2 | `GET /api/article?id=R003&number=3` → texto oficial del artículo en bloques (`p`, tablas), caché 300 s, con `version` y `verification` |
| Fuente del texto | Ponencia de 2º debate en Cámara del 14/12/2026, extraída del **documento Word** (`'Fuente Word'` en el código) |
| Estado por artículo | Dos columnas manuales: `camara` y `senado` con valores `Aprobado` / `Aprobado con modificación` / `Rechazado` / `Pendiente` / `Por verificar` |
| Explicaciones sencillas | Solo **48 de 161** artículos tienen `explain`, `before`, `after`, `example`, `population` |
| IDs | Prefijos `R` (95), `N` (50), `C` (14), `S` (2): parece que distinguen el origen del artículo (radicado, nuevo, comisiones, Senado). Inferencia, no confirmado |
| Votos por congresista | **No tiene.** Solo conteos de artículos por estado |
| Versiones | **No tiene.** Solo la ponencia del 14/12 |
| Cifras al momento de la consulta | Cámara: 26 aprobados, 14 con modificación, 11 rechazados, 110 pendientes. Senado: 91 / 23 / 13 / 34 |

**Esquema de `/api/data` (para inspirarse, no para copiar):**
```json
{ "uvt": 52374, "loadedAt": "ISO", "currentCount": 161,
  "version": "Ponencia de segundo debate en Cámara • 14/12/2026",
  "plenary": { "camara": {"ok": true, "counts": {...}}, "senado": {...} },
  "records": [{ "id": "R003", "current": 3, "topic": "...", "title": "...",
                "searchText": "texto completo", "camara": "Aprobado", "senado": "Aprobado",
                "explain": "...", "before": "...", "after": "...", "example": "...", "population": "..." }] }
```

**Qué tomar de la referencia:** el modelo "estado por artículo y por corporación" alimentado por personas que siguen la transmisión en vivo. Es la única forma de tener el estado casi en tiempo real, porque ninguna fuente oficial lo publica estructurado mientras se vota.
**Qué mejorar:** trazabilidad (quién marcó cada estado, cuándo y con qué evidencia), versiones del texto, voto nominal, explicaciones para los 161 artículos.
**Decisión del autor (17-dic-2026):** se **integra como fuente** (los datos son públicos y el proyecto no tiene fines comerciales), con estas condiciones de neutralidad:
- Todo dato que venga de ahí lleva `oficial: false` y en la interfaz dice "según el seguimiento de duvaliertributaria.pages.dev". La página lleva la marca de una figura política, así que la atribución es obligatoria.
- Se contrasta automáticamente con lo oficial y con la captura propia; las diferencias se muestran, no se esconden.
- Consulta respetuosa: como mucho una vez por minuto a `/api/data` (su propia caché es de 30 s) y `/api/article` en caché local.
- Su lista de 48 explicaciones sencillas se muestra con atribución y nunca reemplaza nuestras propias explicaciones.
- Se recomienda escribirles para avisar del uso y ofrecer colaboración.

Implementado en `pipeline/sources/referencia.py`.

---

## 2. Inventario de fuentes (verificado)

### A. Textos y documentos del trámite

| # | Fuente | Qué trae | Formato / acceso | Frescura | Uso |
|---|---|---|---|---|---|
| A1 | **Ficha oficial Cámara** `https://www.camara.gov.co/ley-rescate-economico/` | Estado, título, números (477/2026C, 328/2026S), autor, fecha de radicación (29/10/2026) y **75 documentos** enlazados: proyecto radicado, ponencias (mayoritaria, negativas, alternativas), texto aprobado en 1er debate, designación de ponentes, **proposiciones por fecha y por bloque** (eliminación y no avaladas), conceptos (ANDI, Dejusticia, DIAN, Fedesoft, etc.), observaciones ciudadanas | HTML de WordPress; los PDF están en `/wp-content/uploads/AAAA/MM/proyectos-ley/publicaciones/proyecto-36548/`. La API REST de WordPress **no** expone los documentos (el post 245020 casi no tiene contenido y la búsqueda en media devuelve 0) → **hay que hacer scraping del HTML** | Se actualiza durante el trámite (ya incluye bloques de proposiciones de la plenaria) | **Fuente primaria #1.** Revisarla cada 15–30 min mientras haya sesión; descargar los PDF nuevos y guardar su hash |
| A2 | **Gaceta del Congreso — Imprenta Nacional** `https://svrpubindc.imprenta.gov.co/senado/` | Publicación oficial de proyectos, ponencias, textos aprobados, **actas de plenaria (con votación nominal)** y conciliaciones. 32.317 registros | JSF/PrimeFaces: lista paginada por número, entidad y fecha; PDF por postback. Hay **enlace directo** por documento: `index2.xhtml?ent=Senado\|Cámara&fec=DD-MM-AAAA&num=N&consec=ID` | Diaria (última gaceta: 16/12/2026). **Las actas de plenaria salen semanas después** | **Fuente oficial de cierre.** De aquí salen el texto definitivo y el voto nominal. El scraping JSF es frágil: usar el enlace directo cuando se conozca `consec` |
| A3 | **Croma — API de Gacetas** (conector MCP ya conectado en la cuenta del autor) | Índice documento por documento de las Gacetas desde 2000, **filtrable por proyecto** (`bill_number=477, bill_year=2026`), tipo (`proyecto`, `ponencia`, `acta`, `texto`, `conciliacion`…), cámara y fecha; búsqueda de texto completo; devuelve el `official_url` de la Imprenta | API de un tercero comercial (Croma). Costo y licencia **por verificar** | `as_of` 16-dic-2026 12:24. Hoy tiene **15 documentos** del PL 477 (radicado en Gaceta 1717 de 4-nov; ponencias de 1er y 2º debate en Gacetas 1958, 2008, 2011, 2012, 2014, 2016, 2019; conceptos en 2008, 2010, 2015) | **Acelerador opcional** para descubrir documentos y el `consec`. Nunca debe ser la única fuente: el dato publicado enlaza a la Imprenta |
| A4 | **Noticias oficiales del Senado** `senado.gov.co/index.php/el-senado/noticias/…` | Comunicados de prensa por sesión (p. ej. impedimentos de 25 congresistas el 15-dic, aprobación en comisiones el 4-dic) | HTML (Joomla) | El mismo día | Hitos de la línea de tiempo (con cita) |
| A5 | **Página de proyecto en el Senado** (AZ Legislativo / Sección de Leyes) | Ficha del 328/2026S | No se encontró una ficha estructurada del 328/2026 | — | Re-verificar en F0. Si no existe, A1 + A2 cubren |

### B. Estado y votaciones mientras se vota (casi en tiempo real)

| # | Fuente | Qué trae | Limitación | Uso |
|---|---|---|---|---|
| B1 | **Cuentas oficiales en X**: @CamaraColombia, @SenadoGovCo | Resultado por votación: artículo o bloque, votos sí/no ("artículo 7… 105 a favor, 52 en contra", "artículo 20 eliminado… 149 Sí, 1 No") | Solo totales, texto libre, sin API gratuita para leer | Captura **manual asistida**: un formulario interno o un issue de GitHub con enlace al post como evidencia |
| B2 | **Transmisión oficial** (Canal Congreso en YouTube, senado.gov.co "Plenaria en vivo") | En pantalla se ve el registro electrónico de la votación nominal | Video; extraerlo automáticamente (OCR) es costoso y propenso a errores | Evidencia para el equipo de seguimiento (marca de tiempo del video) |
| B3 | **App "Mi Senado"** (oficial del Senado; iOS y Android) | Según el Senado: asistencia y votaciones de los senadores durante las sesiones, e historial de votación por senador | Sin API pública documentada. Cubre solo el Senado | **Pedir acceso formal** (derecho de petición o correo a la Secretaría General / Oficina TIC) a los datos o a la API de la app. No hacer ingeniería inversa sin permiso |
| B4 | **Prensa con minuto a minuto** (El Tiempo, La República, Ámbito Jurídico, Kienyke…) | Totales, artículos eliminados, contexto | Secundaria; puede tener errores | Solo contraste, nunca dato primario |
| B5 | **Referencia duvaliertributaria** `/api/data` | Estado por artículo en las dos corporaciones, casi en vivo | Tercero, captura manual | **Fuente integrada con atribución** (decisión del autor) + contraste automático con la captura propia |

### C. Voto nominal por congresista (oficial, con retraso)

| # | Fuente | Estado real verificado | Uso |
|---|---|---|---|
| C1 | **Actas de plenaria en la Gaceta** (A2/A3) | Traen la lista nominal ("votaron electrónicamente por el Sí: …", "votaron manualmente…") | **Fuente oficial del voto nominal.** Parser de PDF + revisión. Llega semanas después |
| C2 | **Derecho de petición** a las Secretarías Generales de Senado y Cámara pidiendo el registro electrónico de cada votación del PL 477 | La ley exige que las votaciones nominales se registren y se vean en tiempo real; La Silla Vacía ya obtuvo votos oficiales por esta vía | **Radicarlo ya** (respuesta en un plazo legal de 15 días hábiles, a verificar). Es la vía más rápida para tener datos oficiales completos |
| C3 | **datos.gov.co — "VOTACIONES SESIONES PLENARIA SENADO"** (`ucmr-52df`) | Esquema ideal (`fecha, fullname, proyecto, vote`), 16.733 filas, **pero la última fecha es 2024-09-25** | Reutilizar el esquema; no sirve para este proyecto salvo que el Senado lo actualice |
| C4 | **Senado — "Asistencia, Votaciones y Verificación"** | Últimos PDF de **2017** | No sirve |
| C5 | **Congreso Visible (Uniandes)** — API `https://apicongresovisible.uniandes.edu.co/apicliente/actividadeslegislativas/getVotaciones?...` | API JSON con buen modelo (`votacion_congresista`, `urlGaceta`, votos a favor/en contra/abstención), 10.205 votaciones, **pero lo más reciente es de 2022**; los filtros de búsqueda parecen no aplicarse | Referencia de modelo de datos y metodología; preguntar si van a cargar el PL 477. Sus fichas de **proyectos y congresistas 2026–2030 sí están al día** |

### D. Congresistas y partidos

| # | Fuente | Estado | Uso |
|---|---|---|---|
| D1 | **datos.gov.co — "REPRESENTANTES PERIODO 2026 - 2027"** (`5pt5-nxdp`) | 362 filas, actualizado 11-nov-2026. ⚠️ **Columnas corridas** (el nombre aparece en `_`, el partido en `apelidos_y_nombre`, el correo en `circunscripcion`) | Directorio de la Cámara, con un normalizador y pruebas |
| D2 | **datos.gov.co — Asistencia plenarias Cámara** (`48i3-vuny`) | Por representante y sesión; último corte agosto de 2026 | Contexto (asistencia), no votos |
| D3 | **senado.gov.co → Senadores** / app Mi Senado | Directorio del Senado | Scraping del directorio |
| D4 | **Congreso Visible** — congresistas 2026–2030 | Al día | Contraste e identificador estable |
| D5 | **datos.gov.co — "Proyectos de Ley" Cámara** (`kcxp-nxum`) | 6.606 filas; último corte 17-sep-2026 (antes del PL 477) | No sirve para este proyecto |

### E. Contexto normativo y numérico

| Fuente | Uso |
|---|---|
| Constitución (art. 338, anualidad), Ley 5ª de 1992 (arts. 129–130; Ley 1431 de 2011) | Sección "por qué la prisa" y metodología de votos |
| Estatuto Tributario (Secretaría del Senado, basedoc) | Capa 3: "qué norma modifica" |
| UVT vigente (resolución DIAN) | Simuladores. La referencia usa 52.374; **verificar contra la resolución oficial de la DIAN** |
| estatuto.co (análisis de terceros sobre el texto de 1er debate: 93 artículos del Estatuto tocados) | Solo contraste, citado |

---

## 3. Arquitectura de ingesta recomendada

```
                ┌─────────── automático ───────────┐        ┌──── humano asistido ────┐
A1 ficha Cámara (HTML+PDF) ─┐                       │        │ B1 X oficiales           │
A2/A3 Gaceta (PDF, índice) ─┼─► pipeline/ingest ─► data/versiones, documentos           │
A4 noticias Senado ─────────┘        │                       │ B2 transmisión          │
                                      ▼                       ▼                          │
                               data/articulos ◄──── data/estado-plenaria (por artículo, │
                                      │              con evidencia: URL del post o min.  │
                                      ▼              del video, autor, hora)  ◄──────────┘
                         contraste: B5 referencia, B4 prensa → alerta si hay diferencias
                                      │
                     C1 actas Gaceta / C2 derecho de petición ─► data/votaciones (nominal oficial)
```

**Reglas para Claude Code:**
1. Cada dato guarda `fuente`, `url`, `fecha_consulta`, `hash` del archivo y `metodo` (`scraping`, `api`, `captura_manual`, `derecho_peticion`).
2. Estados capturados a mano: el PR exige un enlace de evidencia (post oficial o marca de tiempo del video). El contradictor revisa una muestra.
3. Voto nominal: **solo** desde C1 o C2. Mientras tanto: totales de B1 con la etiqueta "nominal pendiente de publicación oficial".
4. Scraping respetuoso: `User-Agent` con contacto, una petición cada pocos segundos, caché por hash, nada de concurrencia contra sitios del Congreso (la Cámara reportó más de 300.000 ciberataques durante la plenaria del 17-dic; no queremos parecer uno).
5. Las versiones del texto salen de los PDF oficiales (A1/A2). El Word que usó la referencia no es público: no depender de él.
6. Croma (A3) se aísla detrás de un adaptador opcional, sin el cual el pipeline sigue funcionando.

## 3b. Pipeline ya escrito

La carpeta `pipeline/` (entregada junto con este documento) implementa las secciones A1, A2 (enlace directo + índice semilla de 15 documentos), B5, D1, la extracción de PDF con OCR de respaldo, la separación del articulado, la alineación entre versiones y la normalización con modelo (Ollama o Claude), con 17 pruebas. Ver `pipeline/README.md`.

## 4. Acciones inmediatas (fuera del código)

1. **Radicar derechos de petición** a las Secretarías Generales de Senado y Cámara: registro electrónico nominal de cada votación del PL 477/2026C – 328/2026S (ponencia, bloques, artículos, proposiciones) en formato abierto (CSV/JSON).
2. **Pedir al Senado** acceso a los datos o a la API de "Mi Senado".
3. **Contactar** al equipo de la referencia y a Congreso Visible para una posible colaboración y para contrastar datos.
4. **Verificar** el costo y los términos de Croma antes de usarlo en un repositorio público.
