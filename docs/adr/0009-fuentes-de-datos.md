# ADR-0009: Fuentes de datos — ficha de la Cámara y Gaceta como primarias; la referencia de terceros se integra atribuida y contrastada

- **Estado:** aceptado tras objeción · integración de la referencia = decisión del autor · **pendiente del autor**: punto 2 y punto 4 de la Respuesta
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

Revisión del 2026-12-17. La integración de la referencia con atribución es **decisión del autor** y no se reabre. Se objeta cómo se implementa.

1. **La mitigación de marca no protege nada: el dominio es la marca.** El ADR dice que no se reproducen "su marca, colores ni logos: solo el nombre del dominio". Pero el nombre del dominio contiene el de la figura política. Si la atribución va dato por dato, ese nombre aparece junto al estado de hasta 161 artículos × 2 corporaciones: exposición repetida y gratuita de una figura política en un sitio que se declara neutral. Además, solo se integra el seguimiento de un actor, sin una regla para los demás.
   - *Riesgo:* que se lea como sesgo hacia esa figura o su sector (pregunta 4), en un proyecto cuyo principal activo es la neutralidad.
   - *Lo resuelve:* sin quitar la atribución visible que pide el autor, (a) el estado principal de cada artículo es el propio (oficial o capturado con evidencia) y el de la referencia solo se muestra cuando no hay propio, o en la vista de contraste; (b) un rótulo de atribución por sección o por tabla, no por fila; (c) una regla de simetría en `POLITICA-EDITORIAL.md`: cualquier seguimiento de terceros, de cualquier orientación, que cumpla los mismos requisitos (datos públicos por artículo y acceso estable) recibe el mismo trato.

2. **Las 48 explicaciones de la referencia no pasan por ninguna guardia.** "Si se muestran, van atribuidas". La atribución no vuelve neutral un texto escrito por un actor con marca política. RNF-04 exige cero términos valorativos en **todo** el contenido publicado. Reproducirlas completas tampoco tiene la autorización de sus autores (derecho de autor, Ley 23 de 1982).
   - *Riesgo:* contenido valorativo de terceros dentro de un sitio neutral, y una posible reclamación de derechos.
   - *Lo resuelve:* que pasen por las mismas guardias de neutralidad y grounding que el contenido propio, y que las que fallen no se muestren; mientras no haya permiso escrito, enlazarlas en vez de copiarlas.

3. **La licencia de `data/` choca con los datos de terceros.** El README y `LICENSE-CONTENT` declaran `data/` bajo CC BY 4.0. Lo que viene de la referencia no tiene licencia declarada. Según la verificación, `ucmr-52df` y `48i3-vuny` de datos.gov.co son CC BY-SA 4.0, y la licencia de `5pt5-nxdp` (D1, base del directorio de la Cámara) no se registró. No se pueden relicenciar datos ajenos, y ShareAlike obliga a publicar lo derivado bajo la misma licencia.
   - *Riesgo:* publicar datos con una licencia que el proyecto no tiene derecho a dar.
   - *Lo resuelve:* verificar y registrar la licencia de D1; separar `data/terceros/` con su propia nota de licencia; poner la excepción explícita en el README y en `LICENSE-CONTENT`; agregar un campo `licencia` por fuente en la API.

4. **Con la arquitectura descrita, "casi en vivo" no se puede lograr.** El flujo es cron de GitHub Actions cada 15 min (que se retrasa en horas pico), PR, revisión, merge, build y despliegue. Durante las sesiones nocturnas no hay nadie asignado para hacer el merge. La captura propia "asistida por issue o PR con evidencia" necesita a alguien mirando la transmisión, y tampoco hay nadie asignado. En la práctica, el estado vendría solo de B5 o llegaría con horas de retraso.
   - *Riesgo:* el sitio dice "casi en vivo" y muestra un estado viejo, o queda dependiendo del tercero, justo lo que este ADR quería evitar.
   - *Lo resuelve:* un RNF de latencia (por ejemplo, ≤ 60 min entre el hecho y su publicación durante sesión) medido con marcas de tiempo; personas y horarios asignados para capturar y aprobar; merge automático para los cambios de estado que traigan evidencia y pasen la validación; la marca "actualizado a las HH:MM" por corporación.

5. **El mapeo de estados confunde categorías y se degrada en silencio.** `referencia.py` convierte "Rechazado" en `eliminado` y cualquier valor desconocido en `por_verificar`. En el trámite, "rechazado" puede ser una proposición negada o un artículo negado, y un artículo eliminado puede venir de una proposición de eliminación aprobada. Si la referencia cambia su esquema o desaparece después de la sanción, `map_estado` devolverá `por_verificar` para todo sin avisar.
   - *Riesgo:* estados mal clasificados o un vaciado masivo del estado que nadie nota.
   - *Lo resuelve:* una prueba de contrato contra un fixture del JSON real de hoy; una alerta (issue automático) si cambian las claves o los valores posibles; no publicar si más de un umbral de artículos pasa a `por_verificar` en una sola corrida; documentar en la metodología la equivalencia entre los estados de la referencia y los propios.

## Respuesta

Se aceptan las 5 objeciones. La integración de la referencia (decisión del autor) se mantiene; **cambia cómo se implementa**:

1. **Exposición y simetría.**
   - (a) El estado **principal** de cada artículo es el propio (oficial o capturado con evidencia). El de la referencia se muestra solo si no hay propio, o en la vista de contraste.
   - (b) Atribución **una vez por sección o tabla**, no por fila.
   - (c) Regla de simetría ya escrita en `POLITICA-EDITORIAL.md`: cualquier seguimiento de terceros, de cualquier orientación, que cumpla los mismos requisitos recibe el mismo trato.
   - El nombre del dominio no se puede evitar porque la atribución lo exige. Se reduce su repetición, no se esconde.
2. **Las 48 explicaciones de la referencia.**
   - **No se copian**: se enlazan ("ver la explicación en la referencia") hasta que haya permiso escrito de sus autores.
   - Si algún día se muestran, pasan por las mismas guardias de neutralidad y grounding.
   - Esto matiza el texto de `FUENTES-DE-DATOS.md` ("se muestra con atribución"). **Se le avisa al autor para que confirme.**
3. **Licencias.**
   - Verificado: D1 (`5pt5-nxdp`) es **CC BY-SA 4.0** (evidencia en `docs/gates/evidencia/F0/d1-licencia.txt`).
   - Los datos de terceros van en `data/terceros/<fuente>/` con su licencia.
   - La excepción ya está en el README, y la API expone `licencia` por fuente.
   - La referencia no declara licencia. Se guardan solo los hechos (el estado de cada artículo) y la atribución, nunca sus textos.
4. **"Casi en vivo".**
   - Nuevo **RNF-15**: ≤ 60 min durante la sesión, y "actualizado a las HH:MM" por corporación.
   - Los cambios de estado que traen evidencia y pasan la validación de esquema se **fusionan automáticamente**. El contenido editorial sigue por PR.
   - La captura propia necesita personas y horarios asignados: **lo decide el autor**. Sin eso, el sitio dirá con honestidad que el estado en vivo viene de la referencia.
5. **Degradación silenciosa.** En la tarea A.6:
   - prueba de contrato contra un fixture del JSON real del 17-dic;
   - un issue automático si cambian las claves o los valores posibles;
   - **no se publica** una corrida en la que más del 10 % de los artículos pase a `por_verificar`;
   - "Rechazado" de la referencia ya no se convierte en `eliminado`: se convierte en `rechazado_segun_tercero`, que se muestra como tal hasta que una fuente propia lo confirme;
   - la equivalencia entre los estados de la referencia y los propios queda documentada en la metodología.

Estado: **aceptado tras objeción**. Pendiente del autor: confirmar el punto 2 y asignar a las personas del punto 4.
