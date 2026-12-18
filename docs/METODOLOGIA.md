# Metodología

> Borrador de la Fase 0. Se completa en F1 (fuentes e ingesta) y F3 (contenido con IA).

## 1. Fuentes

Solo fuentes oficiales para datos y votos: Gaceta del Congreso, Cámara de Representantes, Senado de la República, Ministerio de Hacienda,
Diario Oficial y normas citadas (Constitución, Ley 5.ª de 1992, Ley 1431 de 2011). Las fuentes no oficiales (prensa, academia) solo se
usan como contraste y se etiquetan como tales. Inventario detallado: [`docs/verificacion/`](verificacion/).

Cada dato guarda: URL, documento (p. ej. Gaceta n.º), página o párrafo, fecha de consulta y, para PDF, su hash SHA-256.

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

Totales oficiales siempre; voto nominal solo cuando exista documento oficial. Nunca se infiere un voto individual.

## 5. Correcciones

Cualquier persona puede reportar un error con el botón de cada ficha (issue prellenado). Las correcciones entran por pull request con su fuente
y quedan en el historial público del repositorio.
