# Metodología

> Borrador de la Fase 0. Se completa en F1 (fuentes e ingesta) y F3 (contenido con IA).

## 1. Fuentes

Cada dato declara su **tipo de fuente**, y el sitio lo muestra:

| Nivel | Tipo | Ejemplos |
|---|---|---|
| 1 | Documento oficial | Texto del proyecto en la Gaceta del Congreso, actas de plenaria, Diario Oficial |
| 2 | Respuesta a derecho de petición | Registro de votaciones entregado por una Secretaría General |
| 3 | Transmisión oficial | Resultado leído en pantalla en la transmisión del Congreso (con marca de tiempo, capturado por dos personas) |
| 4 | Comunicado oficial | Notas de prensa de la Cámara y el Senado |
| 5 | Seguimiento de terceros | "Según el seguimiento de duvaliertributaria.pages.dev" (estado por artículo durante las plenarias) |
| 6 | Prensa | Medios de comunicación, siempre con la etiqueta "según prensa" |

Si dos fuentes no coinciden y ninguna es un acta, **se muestran ambas** con su tipo y el dato queda "en revisión" hasta que salga el acta.
El estado propio (oficial o capturado con evidencia) es el principal; el de terceros se muestra cuando no hay propio o en la vista de contraste.
Inventario detallado: [`docs/verificacion/`](verificacion/) y [`FUENTES-DE-DATOS.md`](FUENTES-DE-DATOS.md).

Cada dato guarda: URL, documento (p. ej. Gaceta n.º), página o párrafo, fecha de consulta, tipo de fuente, licencia si es de terceros y, para PDF, su hash SHA-256.

## 2. Del PDF oficial a los datos

1. Descarga respetuosa (caché, límite de tasa, `User-Agent` identificado).
2. Extracción del texto por versión → artículos → párrafos con identificador estable.
3. Validación contra esquema. Si falla, la versión no se publica y se abre un issue.

## 3. Contenido generado con IA

Para cada artículo se generan: frase corta, explicación con ejemplo, analogía, detalle técnico, perfiles afectados con justificación y
explicación de los cambios entre versiones. Cada oración trae su ancla de cita. El prompt está versionado y su hash queda en el dato.

**No hay revisión humana previa.** En su lugar, guardias automáticas que bloquean la pieza si falla cualquiera:

| Guardia | Qué verifica |
|---|---|
| Citas | Cada oración tiene cita válida y el párrafo citado la respalda (segundo pase del modelo + reglas) |
| Números | El ejemplo se recalcula con el simulador correspondiente |
| Neutralidad | Lista de términos valorativos + clasificador |
| Legibilidad | Índice de legibilidad en español dentro del umbral |

Si una pieza falla, se muestra "explicación en preparación" junto al texto oficial.

## 4. Votaciones

- Totales: de la fuente de mayor nivel disponible, con su tipo visible.
- Voto nominal: solo desde el acta publicada en la Gaceta o desde la respuesta oficial a un derecho de petición. Mientras no exista: "voto nominal pendiente de publicación oficial". **Nunca se infiere un voto individual.**
- Se distingue votar sí, votar no, impedimento aceptado, excusa, ausencia y no votar.
- Bancada = partido o movimiento según la fuente oficial vigente en la fecha de la votación. La cohesión se calcula con el índice de Rice, igual para todas las bancadas y solo con votos nominales.

## 5. Correcciones y rectificación

- Cualquier persona puede reportar un error con el botón de cada ficha: un issue de GitHub prellenado o un correo, para quien no tiene cuenta.
- Toda persona nombrada en el sitio (congresistas incluidos) puede pedir la rectificación de un dato sobre sí misma. Se responde en ≤ 5 días hábiles.
- Las correcciones entran por pull request con su fuente y se listan en la página pública "Correcciones".
