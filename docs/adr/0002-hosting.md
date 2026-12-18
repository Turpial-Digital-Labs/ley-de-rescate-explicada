# ADR-0002: Hosting estático — Cloudflare Pages principal y GitHub Pages espejo; Vercel Hobby descartado

- **Estado:** **pendiente del autor** (decisión irreversible reservada: elección de hosting). La recomendación técnica está lista.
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

## Respuesta
