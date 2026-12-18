# Borrador — Derecho de petición: registro nominal de votaciones del PL 477/2026 C – 328/2026 S

> **Estado:** borrador para el autor. **Radicarlo es una acción externa a nombre de la empresa: solo la hace el autor.**
> Se envía en **dos copias**, una a la Secretaría General del Senado y otra a la Secretaría General de la Cámara, cambiando el destinatario.
> Los campos `[ ]` los llena el autor. Las normas citadas se verificaron el 2026-12-17 (ver `docs/gates/evidencia/F0/leyes-1755-1431.txt`).

---

Bogotá D.C., [fecha]

Señor(a)
**Secretario(a) General**
[Senado de la República | Cámara de Representantes]
[correo oficial de radicación / ventanilla]

**Asunto:** Derecho de petición de información — registro electrónico nominal de las votaciones del Proyecto de Ley 477 de 2026 Cámara – 328 de 2026 Senado ("Ley de Rescate Económico")

Respetado(a) Secretario(a):

[Nombre completo], identificado(a) con [tipo y número de documento], en calidad de representante legal de **Turpial Digital Labs SAS**, NIT [ ], con domicilio en [ ], en ejercicio del derecho fundamental de petición (artículo 23 de la Constitución Política y Ley 1755 de 2015), solicito respetuosamente la siguiente **información pública**:

1. El **registro electrónico nominal** de cada votación realizada en [la Plenaria del Senado | la Plenaria de la Cámara] (y, si aplica, en las Comisiones Económicas Conjuntas) sobre el Proyecto de Ley 477 de 2026 Cámara – 328 de 2026 Senado. Incluye las votaciones de proposiciones de archivo, informes de ponencia, bloques de artículos, artículos individuales, proposiciones de eliminación o modificación, impedimentos y reapertura de votaciones.
2. Para cada votación: fecha y hora, objeto votado (por ejemplo, "bloque de 33 artículos: arts. …"), mayoría requerida, resultado y totales.
3. Para cada congresista en cada votación: nombre completo, partido o movimiento, sentido del voto (sí, no) o condición (impedimento aceptado, excusa, no votó), y si el voto fue electrónico o manual, incluidas las correcciones de voto que consten.
4. La relación de **impedimentos** presentados y decididos en el trámite de este proyecto, con su decisión.

**Formato solicitado:** archivo abierto y estructurado (CSV o JSON) con columnas como `fecha, votacion_id, objeto, congresista, partido, voto` (similar al conjunto de datos abiertos "VOTACIONES SESIONES PLENARIA SENADO", `ucmr-52df`, publicado en datos.gov.co). Si no existe en ese formato, se reciben los reportes que genere el sistema electrónico de votación.

**Fundamento:**
- Ley 5ª de 1992, art. 130, modificado por el art. 2 de la Ley 1431 de 2011: *"Como regla general, las votaciones serán nominales y públicas"* y *"las cámaras deberán implementar un sistema electrónico que permita que las votaciones nominales y el sentido del voto de los congresistas y los conteos correspondientes puedan visualizarse en tiempo real, por la Internet en archivos y formatos de fácil acceso y divulgación pública"*.
- Ley 1712 de 2014 (transparencia y acceso a la información pública).
- Ley 1755 de 2015, art. 14, num. 1: *"Las peticiones de documentos y de información deberán resolverse dentro de los diez (10) días siguientes a su recepción."*

**Finalidad:** la información se publicará, con cita de esta respuesta como fuente oficial, en una plataforma ciudadana, neutral y de código abierto que explica el proyecto de ley (https://github.com/Turpial-Digital-Labs/ley-de-rescate-explicada).

Recibo respuesta en: [correo electrónico] — [dirección física].

Atentamente,

[Firma]
[Nombre] — Representante legal, Turpial Digital Labs SAS

---

## Notas para el autor (no forman parte de la petición)

- **Plazo:** 10 días (art. 14, num. 1, Ley 1755 de 2015). Si la autoridad informa antes del vencimiento que no alcanza, el plazo puede ampliarse **hasta el doble** (parágrafo del art. 14). Calcular la fecha límite a partir de la fecha de radicación y registrarla en `data/tramite/` cuando exista.
- La respuesta oficial se publica en el repositorio como evidencia (`tipo_fuente: derecho_peticion`).
- Este borrador no fue revisado por un abogado.
