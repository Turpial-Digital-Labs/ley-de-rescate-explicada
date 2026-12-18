# Política de seguridad

## Cómo reportar una vulnerabilidad

No abra un issue público. Use el reporte privado de GitHub:
<https://github.com/Turpial-Digital-Labs/ley-de-rescate-explicada/security/advisories/new>

Incluya: descripción, pasos para reproducir, impacto y, si puede, una propuesta de corrección.
Responsable: el mantenedor de turno de Turpial Digital Labs SAS (rol, no persona). Confirmamos el recibo en un plazo de 5 días hábiles, incluidos los periodos de vacaciones.

## Alcance

- Sitio estático y su API JSON.
- Servidor MCP (`packages/mcp`).
- Paquete Docker (`docker/`).
- Pipeline de ingesta y de contenido (`pipeline/`), incluido el scraper.

Son de especial interés: inyección de HTML o scripts a través de contenido generado o de datos oficiales, fugas de secretos del pipeline,
peticiones a terceros que violen la política de cero rastreo y abuso del scraper contra servidores oficiales.

## Versiones con soporte

Solo la rama `main`.
