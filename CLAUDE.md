# CLAUDE.md — Ley de Rescate, explicada

Reglas para cualquier sesión de Claude Code (y para cualquier persona) que trabaje en este repositorio.
La especificación completa está en [`docs/PROMPT-MAESTRO.md`](docs/PROMPT-MAESTRO.md); este archivo resume lo que **no se negocia**.

Autor y responsable: **Ing. Edwin Fabián Vesga Escobar, CEO de Turpial Digital Labs SAS**.

## Qué es

Plataforma pública y **neutral** que explica, artículo por artículo y en lenguaje sencillo, la "Ley de Rescate Económico"
(PL 477/2026 Cámara – 328/2026 Senado). Alcance: solo esta reforma. Después de la sanción presidencial pasa a modo archivo.

## Principios no negociables

1. **Neutralidad.** Se describe lo que dice el texto y cómo votó cada quien. Nunca se califica ("bueno", "injusto", "golpe", "alivio"…). Las posiciones de bancada se atribuyen con cita; nunca se suponen.
2. **Trazabilidad.** Cada oración de un resumen apunta al párrafo exacto del texto oficial. Cada número apunta a su fuente con URL y fecha de consulta. **Sin fuente, no se publica.** Si una fuente oficial contradice un dato, gana la fuente oficial y el cambio se registra.
3. **La IA se declara.** El contenido generado con IA lleva siempre la etiqueta "Explicación generada con IA a partir del texto oficial — consulte siempre el texto oficial", el texto oficial queda a un toque y las guardias automáticas (exactitud, citas, neutralidad, legibilidad) bloquean la pieza que falle.
4. **Accesible.** Móvil de gama baja y datos limitados primero. WCAG 2.2 AA. Sin cuentas, sin cookies, sin analítica, sin rastreo, sin peticiones a terceros en tiempo de ejecución.
5. **Costo cero en operación.** Sitio estático. Imágenes e infografías generadas con código (SVG), nunca con modelos generativos de imagen. La IA corre solo en el pipeline de contenido o en local.
6. **Scraping respetuoso** de fuentes oficiales públicas: caché, límites de tasa, `User-Agent` identificado, timeouts, sin saturar servidores.
7. **Comunidad abierta.** Repositorio público; commits, issues y PR legibles.
8. **Votos.** Un voto individual solo se registra desde un documento oficial. Nunca se infiere. Mientras no exista, se muestra el total oficial con la etiqueta "voto nominal pendiente de publicación oficial".
9. **Pictogramas neutros.** Sin logos de partidos, sin rostros de personas reales, sin colores de partidos para codificar posiciones; a favor/en contra/abstención con paleta neutra **y** forma o texto.

## Fuentes (reglas operativas — detalle en ADR-0004, ADR-0006 y ADR-0009)

- **Jerarquía de `tipo_fuente`** (campo obligatorio, sin valor por defecto): `documento_oficial` (texto, Gaceta, acta) > `derecho_peticion` > `transmision_oficial` (con marca de tiempo y doble captura) > `comunicado_oficial` > `tercero` > `prensa`. `oficial` se deriva de este campo; nunca se escribe a mano.
- **"Gana la fuente oficial"** significa: gana la de mayor jerarquía. Si dos fuentes de nivel distinto al acta no coinciden (p. ej. comunicado 58–38 vs. prensa 58–32), se muestran ambas con su tipo y la cifra queda "en revisión" hasta el acta. Nunca se esconde una diferencia.
- **Referencia de terceros (duvaliertributaria.pages.dev)**, decisión del autor: `tipo_fuente: tercero`; texto "según el seguimiento de duvaliertributaria.pages.dev" una vez por sección; solo se muestra cuando no hay estado propio o en la vista de contraste; ≤ 1 petición por minuto; sus explicaciones no se copian (ver ADR-0009). Cualquier otro seguimiento de terceros que cumpla los mismos requisitos recibe el mismo trato.
- **Licencias de terceros:** los datos ajenos viven en `data/terceros/<fuente>/` con su licencia (p. ej. datos.gov.co `5pt5-nxdp` es CC BY-SA 4.0) y la API expone `licencia` por fuente. No se relicencian.
- **Modelo para normalizar:** Ollama local por defecto; Claude por API como alternativa; solo donde las reglas no alcanzan, con salida validada por esquema y caché.
- **Croma** (API comercial de Gacetas) no se usa hasta que el autor apruebe costo y términos.
- **Rectificación:** toda persona nombrada puede pedir corrección de un dato sobre sí misma (RF-23); respuesta en ≤ 5 días hábiles.
- **Evidencia:** toda salida citada como evidencia se archiva en crudo en `docs/gates/evidencia/F<n>/` con fecha.
- Cifras del prompt maestro: ver [`docs/PROMPT-ERRATAS.md`](docs/PROMPT-ERRATAS.md) — prevalece sobre `PROMPT-MAESTRO.md` §1.

## Protocolo de cada fase (F0…F9)

Los gates pueden ser por fase o por **hito** de alcance reducido (ADR-0010: "F2-mínimo"), sin rebajar umbrales. Un ADR queda "propuesto" hasta tener objeción del contradictor y respuesta.


1. `analista-requerimientos` descompone la fase en RF/RNF con criterios de aceptación verificables.
2. `contradictor` objeta el plan; las decisiones no triviales se registran en `docs/adr/NNNN-titulo.md` con su objeción y respuesta.
3. Se implementa con **TDD** (la prueba primero).
4. `revisor-codigo` y, si hay contenido, `auditor-contenido` revisan.
5. `verificador-calidad` mide contra los umbrales de `docs/requerimientos/RNF.md`.
6. `analista-requerimientos` actualiza `docs/requerimientos/matriz-trazabilidad.md`.
7. `contradictor` da el veredicto final. Los veredictos quedan en `docs/gates/F<n>-<agente>.md`.
   Solo entonces: commit `chore(gate): F<n> aprobado`.

Ningún requisito se marca ✅ sin evidencia ejecutada (salida de CI, reporte, captura) enlazada.

## Decisiones que requieren al autor

Solo las irreversibles: nombre de dominio, publicación de repositorios o paquetes, elección final de hosting.
Todo lo demás: decidir, documentar en ADR y continuar.

## Convenciones

- Idioma: español (Colombia) en documentación, contenido, mensajes de commit e interfaz. Identificadores de código en español cuando sean conceptos del dominio (`articulo`, `perfil`, `votacion`).
- Commits convencionales: `feat:`, `fix:`, `docs:`, `chore:`, `test:`, `refactor:`, `ci:`, `data:` (cambios en `data/`), `content:` (contenido generado).
- TypeScript estricto (`strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`). Lint sin errores. Cobertura ≥ 90 % en lógica.
- Versiones de dependencias **fijadas**. Antes de usar una librería o API, verificar su versión y documentación actuales (Context7, documentación oficial, `gh api`, `npm view`); no confiar en la memoria.
- Datos: `data/` es la única fuente de verdad para web, API, MCP y Docker. YAML para lo editable, JSON para lo generado, todo validado contra esquema en CI.
- Contenido generado: siempre escapado/sanitizado; nunca HTML crudo de un modelo.
- Secretos: nunca en el repositorio. `.env.example` documenta las variables.

## Skills y agentes de apoyo

Agentes del proyecto en `.claude/agents/`: `analista-requerimientos`, `contradictor`, `revisor-codigo`, `verificador-calidad`, `auditor-contenido`.
Si están disponibles los skills `turpial:*` (sdlc, test-driven-development, requesting-code-review, verification-before-completion, impeccable, break-ui, mobile-native, dockerfile-generator, github-actions-generator) y el agente `turpial:revisor-independiente`, úsense en las fases correspondientes.

## Entorno de desarrollo de referencia

Windows 11, Node 24, pnpm 12, Python 3.14, Docker Desktop (WSL2), Ollama. El repositorio local vive dentro de OneDrive:
si `node_modules` da problemas de sincronización, excluir la carpeta de OneDrive o mover el clon (se revisa en F1).
