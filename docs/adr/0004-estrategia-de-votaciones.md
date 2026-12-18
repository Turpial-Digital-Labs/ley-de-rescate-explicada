# ADR-0004: Votaciones — totales oficiales ya, voto nominal solo desde la Gaceta o un derecho de petición

- **Estado:** aceptado tras objeción · radicar los derechos de petición: **pendiente del autor**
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

Revisión del 2026-12-17 contra `F0-fuentes-votaciones.md` y `F0-hechos-de-partida.md`.

1. **"Gana la fuente oficial", aplicado a un comunicado de prensa, puede publicar una errata como verdad.** La nota 7844 del Senado dice 58–38 y la prensa dice 58–32. Las votaciones vecinas del mismo Senado: ponencia mayoritaria 59–32 (91 votantes, según prensa), archivo 28–56 (84) y segunda ponencia 28–54 (82). Un 58–32 (90 votantes) encaja con esa asistencia; un 58–38 (96) exige entre 5 y 14 votantes más que en las votaciones del mismo día. Eso no prueba que la nota esté mal, pero un comunicado de prensa institucional no es el registro de la votación: el registro es el acta.
   - *Riesgo:* publicar como "oficial" una cifra con errata y dejar a la prensa como la equivocada, en un dato que se va a citar.
   - *Lo resuelve:* una jerarquía de fuentes de al menos tres niveles: acta o registro oficial, luego comunicado institucional, luego prensa. Si el comunicado y la prensa no coinciden, se muestran las dos sin declarar ganador hasta que salga el acta. Además, una regla automática de plausibilidad (la suma frente al número de votantes de las votaciones del mismo día y frente al número de miembros) que marque la cifra "en revisión", y una consulta a la Secretaría General.

2. **El modelo de votos no representa cómo se vota en el Congreso colombiano.** Faltan los impedimentos: el 15-dic se registraron los de 25 congresistas (nota 7833), y "no votó por impedimento aceptado" no es lo mismo que ausencia ni que un voto en contra. Faltan los votos manuales frente a los electrónicos y las correcciones de voto que constan en el acta. Faltan las votaciones de mayoría absoluta (artículos orgánicos 3, 6, 10, 91–95 y 103, nota 7844), donde el umbral decide el resultado. La prueba "suma de nominales = totales" de RF-10 falla en cuanto un acta registre una corrección.
   - *Riesgo:* mostrar como "ausente" o "no votó" a alguien que se declaró impedido. Es un dato falso sobre una persona real.
   - *Lo resuelve:* un enum de sentido del voto con `si`, `no`, `impedido`, `excusado`, `ausente` y `no_voto`; un campo `mayoria_requerida` en la votación; una tolerancia documentada en la suma, con la nota del acta; y, antes de F4, fixtures sacados de un acta real de 2026 de otro proyecto para probar el parser.

3. **"Cohesión de bancada" puede leerse como sesgo según cómo se defina "bancada".** El ADR no la define. D1 mezcla en la misma columna partidos y la palabra "OPOSICIÓN" (columnas corridas confirmadas en la verificación). Agrupar por gobierno, independientes y oposición (declaraciones del Estatuto de la Oposición, Ley 1909 de 2018) presenta el voto como un enfrentamiento; agrupar por partido no. Además hay congresistas que cambian de partido o de declaración.
   - *Riesgo:* cada forma de agrupar favorece una lectura política, y se escoge sin decirlo.
   - *Lo resuelve:* definir bancada como partido o movimiento según la fuente oficial vigente en la fecha de la votación; si se muestra la declaración del Estatuto de la Oposición, que sea un dato aparte con su fuente; la misma fórmula de cohesión (por ejemplo, el índice de Rice), publicada en la metodología antes de F4 y aplicada igual a todas las bancadas.

4. **El derecho de petición es la ruta crítica del dato más valioso y todavía no hay borrador.** El ADR dice "se prepara en F0/F1", pero no existe en el repositorio, y el plazo legal está "a confirmar" (la Ley 1755 de 2015 fija plazos distintos para las peticiones de documentos e información y para las generales; hay que citarlo). Cada día que no se radica corre la respuesta hacia la segunda quincena de enero, con las fiestas de por medio.
   - *Riesgo:* el sitio sale sin votos nominales durante meses (el retraso de las actas va de 1 a 5 meses, según la verificación) cuando había una vía más rápida.
   - *Lo resuelve:* un borrador en `docs/derechos-de-peticion/` antes del gate F0, dirigido a las dos Secretarías Generales, con el artículo de la ley citado, el formato pedido (CSV o JSON con el esquema de `ucmr-52df`) y la fecha límite de respuesta calculada, para que el autor pueda radicarlo de inmediato.

5. **No hay criterio entre la transmisión oficial y las notas de prensa.** El ADR-0009 acepta la marca de tiempo del video oficial como evidencia del estado de un artículo. Este ADR no dice si un **total** leído en el registro electrónico que se ve en esa misma transmisión vale como total oficial. Hoy el 105–52 del art. 7 y el 59–32 de la ponencia en el Senado solo existen en la prensa, aunque se vieron en pantalla. El principio de no inferir votos individuales no se discute; se objeta el vacío para los totales.
   - *Riesgo:* tratar distinto la misma fuente según el dato, y dejar sin total oficial votaciones que fueron públicas en tiempo real.
   - *Lo resuelve:* decidir de forma explícita si existe un nivel "total oficial (transmisión)" con marca de tiempo, captura doble por dos personas y la etiqueta correspondiente, o explicar por qué no. En ambos casos, aplicar la misma regla en el ADR-0009.

## Respuesta

Se aceptan las 5 objeciones. Enmiendas a la decisión:

1. **Jerarquía de fuentes.** `tipo_fuente` es obligatorio. El orden es:
   documento oficial (acta) > respuesta a derecho de petición > transmisión oficial > comunicado oficial > tercero > prensa.

   Para el bloque de 33 artículos del Senado se publican **las dos cifras**: 58–38 (comunicado oficial, nota 7844) y 58–32 (prensa). El dato queda "en revisión" hasta el acta, y una regla automática de plausibilidad lo marca así.

   Ya está en `CLAUDE.md`, RF-10, `METODOLOGIA.md` y [`PROMPT-ERRATAS.md`](../PROMPT-ERRATAS.md). La consulta a la Secretaría General va dentro del derecho de petición.
2. **Modelo de votos.** RF-10 ya se enmendó con:
   - sentido del voto ∈ {`si`, `no`, `impedido`, `excusado`, `ausente`, `no_voto`};
   - modo del voto (electrónico o manual);
   - `mayoria_requerida`;
   - suma de nominales igual al total, salvo las correcciones anotadas en el acta.

   Antes de F4 se hacen fixtures con un acta real de 2026 de otro proyecto.
3. **Bancada.** Es el partido o movimiento según la fuente oficial vigente en la fecha de la votación. La declaración del Estatuto de la Oposición es un dato aparte, con su fuente. La cohesión se mide con el índice de Rice, publicado en la metodología e igual para todas las bancadas.
4. **Derecho de petición.**
   - El borrador está listo: [`docs/derechos-de-peticion/borrador-votaciones-pl477.md`](../derechos-de-peticion/borrador-votaciones-pl477.md).
   - Cita el art. 130 de la Ley 5.ª, modificado por la Ley 1431 de 2011, y el art. 14 de la Ley 1755 de 2015: **10 días** para documentos e información, ampliables hasta el doble. Ambas normas se verificaron en fuente; la evidencia está en `docs/gates/evidencia/F0/leyes-1755-1431.txt`.
   - Radicarlo le corresponde al autor.
5. **Transmisión oficial.** Existe el nivel `transmision_oficial` **solo para totales**, con tres condiciones: marca de tiempo del video oficial, captura doble por dos personas distintas y la etiqueta "según la transmisión oficial". Nunca vale para votos individuales. La misma regla aplica al estado por artículo (ADR-0009).

Estado: **aceptado tras objeción**. Radicar el derecho de petición queda pendiente del autor.
