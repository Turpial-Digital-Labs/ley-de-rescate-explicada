# ADR-0004: Votaciones — totales oficiales ya, voto nominal solo desde la Gaceta o un derecho de petición

- **Estado:** aceptado. Radicar los derechos de petición es una acción externa: **pendiente del autor**
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-10, RF-11, RF-12

## Contexto

Mostrar "cómo votó cada congresista" es el dato más valioso y el más difícil de obtener. El prompt prohíbe suponer que existe una API y prohíbe inferir votos individuales. Investigación del 2026-12-17 en [`docs/verificacion/F0-fuentes-votaciones.md`](../verificacion/F0-fuentes-votaciones.md):

- **No hay ningún voto nominal publicado** de este proyecto en ninguna fuente: ni actas en la Gaceta, ni datos abiertos, ni Congreso Visible.
- Las fuentes estructuradas de votos nominales están desactualizadas o caídas:
  - `datos.gov.co ucmr-52df` termina el 2024-09-25;
  - la sección "Asistencia, votaciones y verificación" del Senado termina en 2017/2019;
  - la API de Congreso Visible responde **HTTP 500**.
- Las actas de plenaria salen en la Gaceta **entre semanas y unos 5 meses** después de la sesión. La Ley 1431 de 2011 exige publicarlas, pero no fija plazo.
- **Los totales oficiales sí existen** en las notas de prensa de las corporaciones. Ya hay diferencias con la prensa: el bloque de 33 artículos en el Senado fue **58–38 según la nota oficial** (senado.gov.co, noticia 7844) y 58–32 según la prensa.

## Opciones consideradas

| Opción | A favor | En contra |
|---|---|---|
| **Totales oficiales + nominal solo desde C1 (Gaceta) o C2 (derecho de petición)** | Todo dato es oficial y trazable | El voto nominal llega tarde (semanas o meses) |
| Extraer el voto nominal de la transmisión en video (OCR) | Casi en tiempo real | Propenso a errores; un error atribuye un voto falso a una persona real: riesgo reputacional y legal |
| Inferir votos por bancada | Inmediato | Prohibido por los principios del proyecto |

## Decisión

1. **Totales:** se publican los de las notas oficiales de Cámara y Senado, con URL y fecha. Las cifras de prensa solo aparecen como "según prensa" y la diferencia con la cifra oficial se muestra.
2. **Voto nominal:** `nominal: null` y la etiqueta "voto nominal pendiente de publicación oficial" hasta que exista:
   - (a) el acta en la Gaceta, que se carga por PR con el enlace y la página exacta; o
   - (b) la respuesta oficial a un derecho de petición, que se publica en el repositorio como evidencia.
3. **Derechos de petición:** se prepara en F0/F1 un borrador dirigido a las Secretarías Generales de Senado y Cámara. Pide el registro electrónico nominal de cada votación del PL en CSV o JSON e invoca la Ley 1431 de 2011, art. 2. **Radicarlo lo hace el autor**: es una acción externa a nombre de la empresa.
4. **Vigilancia de la Gaceta:** un workflow diario busca actas con votos de este PL. El parser de actas (F4) siempre pasa por revisión en un PR.
5. **Modelo de datos:** se inspira en el esquema de `ucmr-52df` (`fecha, fullname, proyecto, vote`) y en el de Congreso Visible (`votacion_congresista`, `urlGaceta`), citándolos.
6. **Cohesión de bancada:** solo se calcula con votos nominales oficiales, nunca con totales.

## Consecuencias

- Durante semanas, el sitio mostrará totales sin nombres. Es la opción honesta y se explica en la metodología.
- El derecho de petición puede acelerar el voto nominal. El plazo legal para responder se confirma al redactarlo, no se da por hecho.

## Objeción del contradictor

## Respuesta
