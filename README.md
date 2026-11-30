# aspel-skills

Skills de Claude Code para los sistemas Aspel. Cada carpeta de primer nivel con un `SKILL.md` es una skill.

## Skills

- [`aspel-sae-internal-works/`](aspel-sae-internal-works/SKILL.md): funcionamiento interno de Aspel SAE y su base de datos (ventas, compras, inventarios, CxC, CxP).
- [`aspel-coi-internal-works/`](aspel-coi-internal-works/SKILL.md): funcionamiento interno de Aspel COI y su base de datos (catálogo de cuentas, pólizas, periodos y cierres).

## Flujo de trabajo

Los cambios se hacen en este clon. La copia global que usa Claude Code vive en `~/.claude/skills/`.

1. Editar en este repo.
2. `git commit` y `git push`.
3. Sincronizar la copia global:

```
cd /home/wally/Documents/Dev/Repos/aspel-skills
for s in */; do [ -f "$s/SKILL.md" ] && rsync -a --delete "$s" ~/.claude/skills/"$s"; done
```

> `--delete` sobrescribe en la copia global cualquier cambio hecho directo allí. Edita siempre en este repo.

Skill nueva: crear una carpeta con su `SKILL.md` y sincronizar.
