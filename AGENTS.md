# AGENTS.md

Guía para agentes de IA (Claude Code, Codex, Cursor, Copilot, Gemini, etc.) que trabajen en este repo.

## Qué es
Colección de skills en formato Agent Skills (`SKILL.md` con frontmatter `name` y `description`) sobre el funcionamiento interno de Aspel.

## Reglas
- Cada skill es una carpeta de primer nivel con `SKILL.md`. El `name` debe ser igual al nombre de la carpeta.
- Los archivos enlazados dentro de una skill son relativos: copiar la carpeta completa.
- Carpetas con archivo `.draft` son borradores: no se instalan ni se listan como skills disponibles.
- No incluir datos reales de clientes, correos, empresas ni datos bancarios.
- Los cambios entran solo por issue y PR (ver `CONTRIBUTING.md`).

## Instalar
Ver `README.md`. Resumen: `./install.sh <claude|codex|opencode|agents|RUTA>`.
