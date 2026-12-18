# ADR-0002: Hosting estático — Cloudflare Workers (solo assets estáticos) principal y GitHub Pages espejo; Vercel Hobby descartado

- **Estado:** **recomendación — pendiente del autor** (decisión irreversible reservada). El contradictor leyó los términos de Cloudflare el 2026-12-17 (sección abajo)
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RNF-08 ($0/mes), RNF-14 (al menos dos hostings), RNF-07, RF-22

## Contexto

El autor pidió "local primero y luego Vercel o algo de bajo costo". El proyecto pertenece a una empresa (Turpial Digital Labs SAS): es un proyecto sin ánimo de lucro, pero forma parte de su portafolio. El prompt exige verificar si el plan gratuito de Vercel permite ese uso. RNF-14 exige que el mismo build funcione en al menos dos hostings.

## Opciones consideradas

Todos los datos se consultaron el 2026-12-17. Detalle en [`inventario-datos-ia-hosting.md`](../dependencias/inventario-datos-ia-hosting.md) §8.

| Opción | Uso por una empresa | Límites relevantes | Evidencia |
|---|---|---|---|
| **Cloudflare Workers (static assets)** — para sitios nuevos, Cloudflare recomienda Workers en lugar de Pages | Permitido: el contrato de autoservicio no limita el plan gratuito a uso no comercial (ver "Lectura de términos"). Cloudflare puede terminar sin aviso, igual que Vercel | Assets estáticos gratis y sin límite según la página de pricing de Workers; 500 builds/mes; 20 000 archivos por sitio; 25 MiB por archivo | developers.cloudflare.com/pages/platform/limits · /workers/platform/pricing |
| **GitHub Pages** | Permitido como sitio de un proyecto de una organización. Las políticas lo prohíben para "online business, e-commerce" y SaaS, cosa que este proyecto no es | 1 GB por sitio; ancho de banda "suave" de 100 GB/mes; 10 builds/hora | docs.github.com/pages (límites de uso) |
| Vercel Hobby | **No permitido.** Términos de servicio, §4 "Hobby Plan" (`lastUpdated: 2026-10-19`): *"You shall only use the Services under a Hobby plan for your personal or non-commercial use."* No hay definición de "commercial use" en la página | — | https://vercel.com/legal/terms, leída el 2026-12-17 en dos verificaciones independientes |
| Vercel Pro | Permitido | Cuesta dinero cada mes: incumple RNF-08 | — |

## Decisión (recomendada, a la espera del visto bueno del autor)

1. **Producción en Cloudflare Workers con static assets**, que es lo que Cloudflare recomienda hoy para sitios nuevos, con el subdominio gratuito `*.workers.dev` mientras el autor decide el dominio.
   - Condiciones para que las peticiones sigan siendo gratis e ilimitadas: **solo assets**, sin un script de Worker que corra antes (ni `run_worker_first`) y sin Workers Caching.
   - Despliegue con `wrangler` desde GitHub Actions, como artefacto estático idéntico en todos los hostings.
2. **Espejo en GitHub Pages** (`turpial-digital-labs.github.io/ley-de-rescate-explicada`). Cumple RNF-14, pero **no** sirve para conmutar ante fallas sin un dominio propio. Obliga a que el sitio funcione bajo una subruta (`base` configurable).
3. **Vercel Hobby descartado** por sus términos. Vercel Pro solo se reconsidera si aparece presupuesto.
4. Los términos ya se leyeron (ver la sección "Lectura de términos de Cloudflare").
   - Riesgo aceptado: Cloudflare puede terminar el plan gratuito sin aviso y cambiar el subdominio. La continuidad real exige un **dominio propio**, y esa decisión es del autor.
   - El contrato cambia el 15-ene-2027: hay que releerlo antes de esa fecha.

## Consecuencias

- El costo de hosting es $0.
- El dominio propio queda pendiente del autor. Sin él, las URL compartidas cambiarían al migrar: por eso F2 genera URL relativas y prepara redirecciones.
- Cloudflare tiene presencia en Colombia (Bogotá), lo que reduce la latencia. Hay que verificarlo en la medición de F2, no darlo por hecho.

## Lectura de términos de Cloudflare (contradictor, 2026-12-17)

Cumple la condición de la objeción 1 y la Respuesta 1. Todas las páginas se leyeron el **2026-12-17** con WebFetch. Las citas son textuales en inglés. La herramienta corta cada cita en unos 125 caracteres: cuando una frase sigue, se indica con "…". Lo que no se encontró se dice; nada se completó de memoria.

### Documentos leídos

| Documento | URL | Versión o fecha que muestra |
|---|---|---|
| Self-Serve Subscription Agreement (vigente) | https://www.cloudflare.com/terms/ | Sin fecha de "last updated". Aviso en la página: *"An updated version of this agreement goes into effect January 15, 2027."* |
| Self-Serve Subscription Agreement (nueva versión) | https://www.cloudflare.com/terms-update/ | *"Effective as of January 15, 2027"* |
| Website and Online Services Terms of Use | https://www.cloudflare.com/website-terms/ | *"Effective August 1, 2025"* |
| Service-Specific Terms — Developer Platform (Workers y Pages) | https://www.cloudflare.com/service-specific-terms-developer-platform/ | *Last updated: December 14, 2026* |
| Documentación de Pages (portada) | https://developers.cloudflare.com/pages/ | `dateModified` 2026-11-28 |
| Límites de Pages | https://developers.cloudflare.com/pages/platform/limits/ | `dateModified` 2026-11-28 |
| Límites de Workers | https://developers.cloudflare.com/workers/platform/limits/ | `dateModified` 2026-12-17 |
| Precios de Workers | https://developers.cloudflare.com/workers/platform/pricing/ | `dateModified` 2026-12-08 |
| Migración de Pages a Workers | https://developers.cloudflare.com/workers/static-assets/migrate-from-pages/ | `dateModified` 2026-11-30 |

**Acceptable Use Policy:** **no existe como documento aparte**. `https://www.cloudflare.com/acceptable-use-policy/` responde **404**, y la página de Service-Specific Terms no enlaza ninguna "Acceptable Use Policy" ni "Acceptable Hosting Policy". El uso aceptable está en la **§2.7 "Acceptable Use"** del Self-Serve Subscription Agreement, que remite a https://www.cloudflare.com/trust-hub/abuse-approach/ (esa página no se leyó). Una "Acceptable Hosting Policy" aparece mencionada en el blog de Cloudflare, pero **no se encontró su texto vigente**.

### Las cuatro preguntas que se le hicieron a Vercel

**1. ¿Se permite el uso de una empresa en el plan gratuito?** **Sí. No se encontró ninguna restricción a uso personal o no comercial.**

- Preámbulo del Self-Serve Subscription Agreement: *"If you are entering into this Agreement on behalf of a company, organization, or another legal entity"* … *"representing to Cloudflare that you have the authority to bind such Entity to this Agreement."*
- §2.6, definición del plan gratuito: *"We may offer free or trial versions of the Services ("Free Services") from time to time."*
- La versión del 15-ene-2027 dice lo mismo, y tampoco tiene restricción no comercial.
- En Service-Specific Terms (Developer Platform) no hay restricción de plan gratuito ni de uso comercial.
- Diferencia con Vercel Hobby, §4: *"personal or non-commercial use"*. **En Cloudflare no hay una cláusula equivalente.**

**2. ¿Usan el contenido para entrenar IA?** **No se encontró ninguna mención a IA, machine learning ni entrenamiento de modelos** en el Self-Serve Subscription Agreement (ni en la versión vigente ni en la de 2027). La licencia sobre el contenido está limitada a prestar el servicio:

- §2.5.1: *"you hereby grant us a non-exclusive, fully sublicensable, worldwide, royalty-free right to collect, use, copy, store, transmit, modify and create derivative works of Customer Content"* … *"in each case to the extent necessary to provide the Services."*
- Developer Platform, §5: *"Cloudflare does not reference or use any Customer Content except as needed to provide the Services."*
- **Matiz:** los datos de tráfico ("Network Data", §2.5.5) son otra cosa. Se definen como *"all models, observations, reports, analyses, statistics, databases and other information"* … *"derived by Cloudflare from server, network or traffic data"*, y *"[Cloudflare] shall have the right to use Network Data for purposes of providing, maintaining, developing, and improving its Services."* No mencionan IA, pero tampoco la excluyen. Esto incluye metadatos de los visitantes del sitio, como la IP.
- Los Website Terms de 2025 hablan de IA solo para prohibir que **terceros** usen bots para entrenar modelos con los materiales de Cloudflare. Además, no aplican al hosting: *"THESE TERMS DO NOT APPLY TO YOUR ACCESS AND USE OF THE CLOUDFLARE PRODUCTS AND SERVICES"* … *"PROVIDED UNDER THE SELF-SERVE SUBSCRIPTION AGREEMENT"*.

**3. ¿Qué dicen sobre la terminación?** **Lo mismo que se le objetó a Vercel: pueden cerrar la cuenta sin aviso y sin motivo.**

- §8: *"We may at our sole discretion terminate your user account or Suspend or terminate your use or access to the Service"* … *"at any time, with or without notice for any reason or no reason at all."*
- §8: *"We also reserve the right to modify or discontinue the Service at any time"*.
- §2.6, plan gratuito: el servicio es gratis hasta *"(c) termination of the Free Service by Cloudflare in our sole discretion."* … *"We will have no liability for any harm or damage arising out of or in connection with any Free Services."*
- Developer Platform, §6: por subdominios engañosos u ofensivos o por phishing, *"it may suspend or terminate your account and/or project(s) immediately."*
- Developer Platform, §7, que **afecta a la URL gratuita**: *"Cloudflare may change Cloudflare Workers/Pages subdomain names of projects hosted at workers.dev or pages.dev."* Cloudflare intentará avisar con al menos una semana. *"For clarity, this right does not apply to Customer's custom domains used for Workers/Pages."*
- Ley y foro: *"This Agreement will be governed by the laws of the State of California"*, con arbitraje vinculante (§17). Los cambios del contrato no tienen un plazo fijo de aviso: *"we will use reasonable efforts to contact you"*.

**4. ¿Qué límites tiene el plan gratuito?**

- Contrato, §2.2.1(b) y (c): no *"create an undue burden on the Services or the networks"* ni *"circumvent Service-specific usage limits, quotas, or other restrictions"*.
- Developer Platform, §1: *"Cloudflare may temporarily limit your storage and/or the number of requests you can make or receive"*, si eso sobrecarga su red.
- No se encontró en el contrato vigente ninguna cláusula de "uso desproporcionado" ni la antigua restricción sobre contenido que no sea HTML.
- **Workers (static assets), plan Free:**
  - *"Files per Worker version | 20,000 | 100,000"* (Free | Paid);
  - *"Individual file size | 25 MiB | 25 MiB"*;
  - *"Accounts on the Workers Free plan have a daily request limit of 100,000 requests, resetting at midnight UTC."*;
  - precios: *"Requests to static assets are free and unlimited."* y *"Only requests that hit a Worker will count against your limits and your bill."*
  - **Advertencia de la misma página:** con Workers Caching activo, *"requests served from the Worker's cache are billed at the same per-request rate as requests that invoke the Worker"*.
- **Pages, plan Free:**
  - *"Cloudflare Pages sites can contain up to 20,000 files on the Free plan."*;
  - *"The maximum file size for a single Cloudflare Pages site asset is 25 MiB."*;
  - 500 builds por mes, 1 build a la vez y 100 dominios propios por proyecto;
  - no se declara un límite de ancho de banda para los assets estáticos.

### Pages frente a Workers Static Assets (objeción 4)

- La portada de la documentación de Pages dice: *"For new static sites and full-stack applications, start with Cloudflare Workers."* Su descripción: *"For new static and full-stack applications, use Cloudflare Workers."*
- No se encontró ningún texto que declare Pages obsoleto o en mantenimiento.
- La guía de migración: *"Like Pages, requests for static assets on Workers are free"*.

### Conclusión

1. Ninguna de las dos cláusulas que descartaron a Vercel Hobby aparece en Cloudflare: no hay restricción no comercial ni uso declarado del contenido para entrenar IA. **Cloudflare sigue siendo viable para una SAS en el plan gratuito.**
2. **El riesgo de terminación es igual al de Vercel:** cierre a discreción, sin aviso y sin responsabilidad en el plan gratuito. Además, Cloudflare puede cambiar el subdominio `*.pages.dev` o `*.workers.dev`. Eso refuerza la Respuesta 3: la única continuidad real es un **dominio propio** (decisión del autor), y el espejo de GitHub Pages solo cumple RNF-14.
3. Según la Respuesta 4, el producto debe ser **Workers con static assets**, no Pages, porque es lo que Cloudflare recomienda hoy para sitios nuevos. Los límites relevantes no cambian (20 000 archivos y 25 MiB). Condiciones:
   - desplegar **solo assets**, sin script de Worker que corra antes (ni `run_worker_first`) y sin Workers Caching, para que las peticiones sigan siendo gratis e ilimitadas;
   - antes de presentarle la decisión al autor, actualizar el título y la Decisión de este ADR, y la lista de RNF-14.
4. Los "Network Data" incluyen las IP de los visitantes procesadas por el CDN. El punto 7 de `AVISO-LEGAL.md` ("no recoge datos personales") es cierto para el proyecto, pero debe aclarar que el proveedor de hosting procesa registros técnicos.

## Objeción del contradictor

Revisión del 2026-12-17 contra `inventario-datos-ia-hosting.md` §8 y sus riesgos 11 y 12.

1. **Se le pide al autor una decisión irreversible sin haber leído el contrato del proveedor recomendado.** A Vercel se le leyeron los términos con lupa: §3 (uso del contenido para entrenar IA), §4 (solo uso no comercial) y la cláusula de cierre sin aviso. A Cloudflare no se le leyó nada: el inventario lo reconoce (riesgo 12) y este ADR lo deja para "antes del primer despliegue" (punto 4). Esa asimetría inclina la balanza sin evidencia.
   - *Riesgo:* que el autor apruebe Cloudflare y después aparezca una cláusula equivalente a las que descartaron a Vercel (uso del contenido, terminación, uso aceptable o restricciones del plan gratuito).
   - *Lo resuelve:* leer y citar **antes de presentar la decisión al autor**, no antes del despliegue, el Self-Serve Subscription Agreement, los Website and Online Services Terms y la Acceptable Use Policy de Cloudflare, con las mismas cuatro preguntas que se le hicieron a Vercel: uso por una empresa, uso del contenido para IA, terminación y límites del plan gratuito. Hasta entonces el estado debe decir "recomendación provisional". Esa lectura le corresponde al contradictor y es condición del gate F0.

2. **El propio CDN puede romper RNF-07 (0 cookies, 0 terceros) en producción.** Cloudflare puede agregar en la respuesta funciones de zona que no existen en el build local: gestión de bots con la cookie `__cf_bm`, desafíos en `/cdn-cgi/challenge-platform/`, Email Obfuscation, Rocket Loader o Web Analytics de Pages, que es opcional. La prueba de privacidad prevista (`e2e/privacidad.spec.ts`) corre contra el build servido en local.
   - *Riesgo:* el sitio promete "sin cookies ni rastreo" y en producción pone una cookie.
   - *Lo resuelve:* correr la prueba de privacidad también contra la URL de producción y contra la del espejo después de cada despliegue; dejar en este ADR la lista de ajustes de Cloudflare que deben estar apagados, con una captura de la configuración.

3. **El "espejo de respaldo" no respalda a nadie sin un dominio propio.** Si Cloudflare cae o suspende la cuenta, los enlaces que circulan por WhatsApp apuntan a `*.pages.dev` y no pasan solos al espejo de GitHub Pages. Además, dos copias públicas del mismo contenido sin `rel=canonical` compiten entre sí, y las tarjetas Open Graph necesitan URL absolutas distintas en cada copia.
   - *Riesgo:* una continuidad que solo existe en el papel, contenido duplicado y vistas previas rotas en una de las dos copias.
   - *Lo resuelve:* (a) decir con todas las letras que el espejo sirve para cumplir RNF-14, no para conmutar ante fallas, **o** pedirle ya al autor el dominio propio, con un DNS que permita cambiar de origen; (b) `canonical` hacia producción en las dos copias; (c) URL absolutas de Open Graph configuradas por entorno y probadas en ambos.

4. **No se verificó el estado del producto ni quién es dueño de la cuenta.** El inventario menciona "Cloudflare Pages (o Workers Static Assets)". Si Cloudflare ya recomienda Workers para proyectos nuevos (hay que verificarlo en su documentación actual), Pages podría quedar en mantenimiento durante la vida del proyecto. El ADR tampoco dice a nombre de quién queda la cuenta (la empresa o una persona) ni quién más tiene acceso.
   - *Riesgo:* una migración forzada a mitad del trámite, o perder el control del despliegue si la única persona con acceso no está disponible.
   - *Lo resuelve:* citar la documentación vigente sobre Pages frente a Workers Static Assets y elegir el producto que Cloudflare recomienda hoy (el despliegue desde Actions con `wrangler` sirve para los dos); cuenta a nombre de la empresa, con al menos dos personas administradoras, y anotarlo aquí.

## Respuesta

Se aceptan las 4 objeciones:

1. **Términos de Cloudflare.**
   - El estado pasa a **"recomendación provisional"**.
   - El contradictor lee y cita, **antes de presentarle la decisión al autor y como condición del gate F0**, los términos de autoservicio y la política de uso aceptable de Cloudflare.
   - Usa las mismas cuatro preguntas que se le hicieron a Vercel: uso por una empresa, uso del contenido para IA, terminación y límites del plan gratuito.
   - El resultado queda en su veredicto del gate.
2. **El CDN puede romper la privacidad.**
   - RNF-07 ya se extendió a producción y al espejo después de cada despliegue.
   - Antes del primer despliegue se documenta aquí, con captura, la lista de funciones de Cloudflare que deben estar apagadas: gestión de bots, Email Obfuscation, Rocket Loader y Web Analytics.
3. **El espejo.**
   - Se dice con todas las letras: **el espejo de GitHub Pages sirve para cumplir RNF-14, no para conmutar ante fallas**. La continuidad real exige un dominio propio con un DNS que permita cambiar de origen, y esa decisión es del autor.
   - `rel=canonical` apunta a producción en las dos copias.
   - Las URL absolutas de Open Graph se configuran por entorno y se prueban en ambas.
4. **Producto y cuenta.**
   - Antes de desplegar se cita la documentación vigente de Pages frente a Workers Static Assets. Se usa el producto que Cloudflare recomiende; el despliegue con `wrangler` desde Actions sirve para los dos.
   - La cuenta queda **a nombre de Turpial Digital Labs SAS**, con al menos dos personas administradoras. Esto es una acción del autor.

Estado: **recomendación provisional, pendiente del autor**.
