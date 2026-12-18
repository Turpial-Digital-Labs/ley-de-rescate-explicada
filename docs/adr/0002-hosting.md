# ADR-0002: Hosting estático — Cloudflare Pages principal y GitHub Pages espejo; Vercel Hobby descartado

- **Estado:** **recomendación provisional — pendiente del autor** (decisión irreversible reservada); condición: lectura de términos de Cloudflare por el contradictor
- **Fecha:** 2026-12-17
- **Requisitos relacionados:** RNF-08 ($0/mes), RNF-14 (al menos dos hostings), RNF-07, RF-22

## Contexto

El autor pidió "local primero y luego Vercel o algo de bajo costo". El proyecto pertenece a una empresa (Turpial Digital Labs SAS): es un proyecto sin ánimo de lucro, pero forma parte de su portafolio. El prompt exige verificar si el plan gratuito de Vercel permite ese uso. RNF-14 exige que el mismo build funcione en al menos dos hostings.

## Opciones consideradas

Todos los datos se consultaron el 2026-12-17. Detalle en [`inventario-datos-ia-hosting.md`](../dependencias/inventario-datos-ia-hosting.md) §8.

| Opción | Uso por una empresa | Límites relevantes | Evidencia |
|---|---|---|---|
| **Cloudflare Pages** | En las páginas consultadas no se encontró restricción comercial. **Faltan por leer los términos de servicio generales de Cloudflare** | Assets estáticos gratis y sin límite según la página de pricing de Workers; 500 builds/mes; 20 000 archivos por sitio; 25 MiB por archivo | developers.cloudflare.com/pages/platform/limits · /workers/platform/pricing |
| **GitHub Pages** | Permitido como sitio de un proyecto de una organización. Las políticas lo prohíben para "online business, e-commerce" y SaaS, cosa que este proyecto no es | 1 GB por sitio; ancho de banda "suave" de 100 GB/mes; 10 builds/hora | docs.github.com/pages (límites de uso) |
| Vercel Hobby | **No permitido.** Términos de servicio, §4 "Hobby Plan" (`lastUpdated: 2026-10-19`): *"You shall only use the Services under a Hobby plan for your personal or non-commercial use."* No hay definición de "commercial use" en la página | — | https://vercel.com/legal/terms, leída el 2026-12-17 en dos verificaciones independientes |
| Vercel Pro | Permitido | Cuesta dinero cada mes: incumple RNF-08 | — |

## Decisión (recomendada, a la espera del visto bueno del autor)

1. **Producción en Cloudflare Pages** con el subdominio gratuito `*.pages.dev` mientras el autor decide el dominio. El despliegue sale desde GitHub Actions como artefacto estático, no con el build de Cloudflare, para que el artefacto sea idéntico en todos los hostings.
2. **Espejo en GitHub Pages** (`turpial-digital-labs.github.io/ley-de-rescate-explicada`). Cumple RNF-14 y sirve de respaldo si Cloudflare falla. Obliga a que el sitio funcione bajo una subruta (`base` configurable).
3. **Vercel Hobby descartado** por sus términos. Vercel Pro solo se reconsidera si aparece presupuesto.
4. Antes del primer despliegue en Cloudflare, el contradictor lee los términos de servicio generales de Cloudflare (los "Self-Serve Subscription Agreement") y deja la cita en este ADR.

## Consecuencias

- El costo de hosting es $0.
- El dominio propio queda pendiente del autor. Sin él, las URL compartidas cambiarían al migrar: por eso F2 genera URL relativas y prepara redirecciones.
- Cloudflare tiene presencia en Colombia (Bogotá), lo que reduce la latencia. Hay que verificarlo en la medición de F2, no darlo por hecho.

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
