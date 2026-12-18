# ADR-0009: Fuentes de datos — ficha de la Cámara y Gaceta como primarias; la referencia de terceros se integra atribuida y contrastada

- **Estado:** aceptado. La integración de la referencia es una **decisión del autor** (`docs/PROMPT-ANEXO-FUENTES.md`, punto 3)
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RF-02, RF-04, RF-09, RF-11, RF-20, RNF-10, RNF-13

## Contexto

El autor entregó [`docs/FUENTES-DE-DATOS.md`](../FUENTES-DE-DATOS.md), una investigación de fuentes, y pidió registrarla en un ADR y re-verificar cada fuente. La re-verificación del 2026-12-17 está en [`F0-fuentes-votaciones.md` §3](../verificacion/F0-fuentes-votaciones.md) y [`F0-hechos-de-partida.md`](../verificacion/F0-hechos-de-partida.md).

### Resultado de la re-verificación

| Fuente | Estado | Cambio respecto del documento |
|---|---|---|
| A1, ficha de la Cámara | ✅ | **75** PDF únicos. El "83+" del README del pipeline no se confirma: hay que corregirlo en F1. Una proposición aparece duplicada con dos nombres de archivo |
| A2, Imprenta Nacional | ✅ / ⚠️ | El enlace directo `index2.xhtml?...&consec=` existe, pero **no entrega el PDF con un GET**: usa un postback JSF con clic automático. F1 debe reproducir el postback o usar un navegador sin interfaz, con moderación |
| A2 / A1, Gaceta 1958 | ❓ | El índice semilla dice que las ponencias de primer debate están en la Gaceta 1958. La ficha de la Cámara dice 1971, más 1935, 1936 y 1974. Se resuelve en F1 abriendo los PDF |
| A3, Croma | ❓ | No consultado: falta verificar costo y términos. Queda fuera hasta que el autor los apruebe |
| A4, noticias del Senado | ✅ | Activas. Ya son fuente de totales oficiales (por ejemplo, el 58–38) |
| A5, ficha del Senado del 328/2026 | ❓ | No existe o no es accesible. A1 y A2 la cubren |
| B5, referencia | ✅ | `/api/data` responde (≈613 KiB, `max-age=30`, Cloudflare). Conteos de la Cámara: 26/13/11/111, con un cambio frente al documento del autor |
| C3, C4, C5 | ✅ / ❓ | Sin datos de este PL (ver ADR-0004). La API de Congreso Visible responde HTTP 500 |
| D1, representantes en datos.gov.co | ✅ | 362 filas, actualizadas el 2026-11-11. **Columnas corridas confirmadas**: hace falta un normalizador con pruebas |
| E, UVT | ✅ / ⚠️ | UVT 2026 = $52.374 (Resolución DIAN 000238 de 2025). La UVT 2027 está **en proyecto** (la prensa reporta $55.673): los simuladores deberán usar la definitiva |

## Decisión

1. **Fuentes primarias oficiales:**
   - **A1**, ficha de la Cámara, por scraping de HTML y descarga de PDF con hash;
   - **A2**, Gaceta, para los textos definitivos y las actas;
   - **A4**, noticias de las corporaciones, para hitos y totales.
2. **Estado por artículo casi en vivo:** captura propia asistida, como un issue o PR con evidencia (un post oficial o la marca de tiempo del video), más la **referencia B5 integrada con atribución**, por decisión del autor, con estas reglas:
   - `fuente.oficial: false` en cada dato;
   - texto visible en la interfaz: "según el seguimiento de duvaliertributaria.pages.dev";
   - contraste automático con la captura propia y con lo oficial, y **las diferencias se muestran**;
   - como máximo **1 petición por minuto** a `/api/data`, y `/api/article` desde caché local;
   - sus 48 explicaciones nunca reemplazan las propias y, si se muestran, van atribuidas.
3. **Neutralidad de la referencia:** según el documento del autor, la página lleva la marca de una figura política. Por eso la atribución es obligatoria, y la interfaz **no** reproduce su marca, colores ni logos: solo el nombre del dominio como fuente.
4. **Croma (A3):** queda fuera hasta que el autor apruebe su costo y sus términos. Si se aprueba, entra detrás de un adaptador opcional; sin él, el pipeline funciona igual.
5. **Metadatos obligatorios en cada dato:** `fuente`, `url`, `fecha_consulta`, `hash` (para archivos) y `metodo` (ADR-0006).
6. **Contacto institucional:** se proponen al autor estas comunicaciones, todas externas y a su nombre:
   - a la referencia, para avisar del uso y ofrecer colaboración;
   - a Congreso Visible, por la API caída con la traza SQL expuesta;
   - a la Cámara, por las columnas corridas de `5pt5-nxdp`;
   - al Senado, por `ucmr-52df` y la app Mi Senado.

## Consecuencias

- El estado casi en vivo depende en parte de un tercero no oficial. Se mitiga con la captura propia y con la visibilidad de las diferencias.
- Hacer scraping de JSF es frágil: las pruebas usan fixtures guardados y las fallas abren un issue sin romper el build (RNF-13).

## Objeción del contradictor

## Respuesta
