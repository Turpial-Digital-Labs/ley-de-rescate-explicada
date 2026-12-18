# Anexo al prompt maestro — Fuentes y pipeline (17-dic-2026, 21:45)

Este anexo complementa `docs/PROMPT-MAESTRO.md` (sección 11 y Fase 1). Léelo antes de cerrar la Fase 0.

1. **Lee `docs/FUENTES-DE-DATOS.md`.** Es la investigación verificada de fuentes: cómo funciona la referencia (Google Sheets llenada a mano y servida por Cloudflare Pages Functions en `/api/data` y `/api/article`), qué fuentes oficiales existen, qué tan frescas están en realidad y la arquitectura de ingesta recomendada. Regístralo en un ADR de fuentes y re-verifica cada una.
2. **El pipeline ya existe en `pipeline/`** (Python, 17 pruebas). No lo reescribas. Pasos:
   `cd pipeline && pip install -e ".[dev]" && pytest -q`, luego `python -m pipeline.cli fuentes`.
   Corrige lo que revele la primera corrida real y complétalo según "Pendiente" en `pipeline/README.md`. Pasa por los gates igual que el resto del código.
3. **Referencia duvaliertributaria.pages.dev = fuente integrada CON atribución** (decisión del autor). Siempre `oficial: false`, con el texto visible "según el seguimiento de duvaliertributaria.pages.dev", contraste automático con lo oficial y como mucho una consulta por minuto.
4. **Voto nominal:** solo desde actas de la Gaceta o respuesta a derecho de petición. Mientras tanto: totales oficiales + etiqueta "nominal pendiente".
5. **Modelo para normalizar:** Ollama local por defecto (el autor ya lo tiene instalado) y Claude por API como alternativa. Se usa solo donde las reglas no alcanzan, con salida validada por esquema y caché.
