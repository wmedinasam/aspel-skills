# aspel-skills

Skills para agentes de IA sobre los sistemas Aspel. Cada carpeta de primer nivel con un `SKILL.md` es una skill.

## Skills

- [`aspel-sae-internal-works/`](aspel-sae-internal-works/SKILL.md): funcionamiento interno de Aspel SAE y su base de datos (ventas, compras, inventarios, CxC, CxP).
- [`aspel-coi-internal-works/`](aspel-coi-internal-works/SKILL.md): funcionamiento interno de Aspel COI y su base de datos (catálogo de cuentas, pólizas, periodos y cierres).
- [`aspel-banco-internal-works/`](aspel-banco-internal-works/SKILL.md): funcionamiento interno de Aspel BANCO y su base de datos (cuentas bancarias, movimientos, conciliación, integración SAE/COI y CFDI).

## Borradores

Estas skills están en borrador y no se instalan (`.draft`):

- `aspel-noi-internal-works/`: Aspel NOI (nómina).
- `aspel-prod-internal-works/`: Aspel PROD (producción).

## Compatibilidad por agente

| Agente | Cómo usar las skills |
|---|---|
| Claude Code | `./install.sh claude` |
| Codex | `./install.sh codex` |
| OpenCode | `./install.sh opencode` |
| Otros con `~/.agents/skills` | `./install.sh agents` |
| Cursor, Copilot, Gemini u otros sin soporte de skills | Indicar en sus instrucciones la ruta del `SKILL.md`, o usar `AGENTS.md` del repo |

## Instalación

Requiere `bash`. Usa `rsync` si está disponible; si no, copia con `cp`. Desde la raíz del repo:

```
./install.sh claude     # Claude Code      -> ~/.claude/skills/
./install.sh codex      # Codex            -> ~/.codex/skills/
./install.sh opencode   # OpenCode         -> ~/.config/opencode/skills/
./install.sh agents     # ~/.agents/skills
./install.sh all        # los cuatro anteriores
./install.sh RUTA       # cualquier otra carpeta de skills
```

Cada skill se copia a `<destino>/<nombre-de-la-carpeta>/`. Si ya existe una copia con el mismo nombre, se reemplaza por completo, así que cualquier cambio hecho directo en la copia instalada se pierde.

Las rutas base se pueden cambiar con `CLAUDE_HOME`, `CODEX_HOME` o `XDG_CONFIG_HOME`.

### Claude Code

`./install.sh claude`. Las skills quedan disponibles en todos tus proyectos. Para un solo proyecto, instala en `RUTA` = `<proyecto>/.claude/skills`.

### Otros agentes

Cualquier agente que lea archivos Markdown puede usar estas skills:

1. Si el agente tiene un directorio de skills, instala con `./install.sh RUTA`.
2. Si no lo tiene, indícale la ruta del `SKILL.md` que corresponda en sus instrucciones (por ejemplo, `AGENTS.md`). Los archivos enlazados dentro de cada skill son relativos, así que copia la carpeta completa, no solo el `SKILL.md`.

## Agregar una skill

1. Crear una carpeta de primer nivel con un `SKILL.md`. El campo `name` del frontmatter debe ser igual al nombre de la carpeta.
2. Agregar una línea en la lista de *Skills* de este README.
3. Si la skill está lista para uso, no crear `.draft`. Si no, crear un archivo `.draft` en su carpeta.
4. Ejecutar `./install.sh` con el destino que corresponda.
