#!/usr/bin/env bash
# Instala las skills de este repo.
# Uso:
#   ./install.sh <claude|codex|opencode|agents|all|RUTA>   copia skills a un directorio de skills
#   ./install.sh --rules <PROYECTO>                        escribe reglas para Cursor, Copilot, Gemini y AGENTS.md
# Omite las skills marcadas como borrador (archivo .draft en su carpeta).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MARK_START="<!-- aspel-skills:start -->"
MARK_END="<!-- aspel-skills:end -->"

usage() {
  echo "Uso: $0 <claude|codex|opencode|agents|all|RUTA>" >&2
  echo "     $0 --rules <PROYECTO>" >&2
  exit 1
}

target_dir() {
  case "$1" in
    claude)   echo "${CLAUDE_HOME:-$HOME/.claude}/skills" ;;
    codex)    echo "${CODEX_HOME:-$HOME/.codex}/skills" ;;
    opencode) echo "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills" ;;
    agents)   echo "$HOME/.agents/skills" ;;
    *)        echo "$1" ;;
  esac
}

copy_dir() {
  local src="$1" dst="$2"
  if command -v rsync >/dev/null 2>&1; then
    rsync -a --delete "$src" "$dst"
  else
    rm -rf "$dst" && mkdir -p "$(dirname "$dst")" && cp -R "${src%/}" "$dst"
  fi
}

install_to() {
  local dest="$1" dir name
  mkdir -p "$dest"
  for dir in "$REPO"/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    if [ -f "$dir/.draft" ]; then
      echo "  omitida (borrador): $(basename "$dir")"
      continue
    fi
    name="$(basename "$dir")"
    copy_dir "$dir" "$dest/$name/"
    echo "  instalada: $name -> $dest/$name"
  done
}

skill_index() {
  local dir name desc
  for dir in "$REPO"/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    [ -f "$dir/.draft" ] && continue
    name="$(basename "$dir")"
    desc="$(sed -n 's/^description: *//p' "$dir/SKILL.md" | head -1 | tr -d '"')"
    echo "- \`$name\`: $desc"
    echo "  Archivo: $REPO/$name/SKILL.md"
  done
}

rules_block() {
  echo "$MARK_START"
  echo "## Skills de Aspel"
  echo
  echo "Antes de trabajar con un sistema Aspel, lee el SKILL.md correspondiente:"
  echo
  skill_index
  echo
  echo "Para el detalle de cada módulo, sigue los enlaces dentro del SKILL.md."
  echo "$MARK_END"
}

# Reemplaza el bloque entre marcadores, o lo agrega al final si no existe.
upsert() {
  local file="$1" block="$2" tmp
  mkdir -p "$(dirname "$file")"
  if [ -f "$file" ] && grep -qF "$MARK_START" "$file"; then
    tmp="$(mktemp)"
    sed "/$MARK_START/,/$MARK_END/d" "$file" > "$tmp"
    mv "$tmp" "$file"
  fi
  printf '\n%s\n' "$block" >> "$file"
  echo "  escrito: $file"
}

rules_mode() {
  local proj="$1" block
  [ -d "$proj" ] || { echo "No existe: $proj" >&2; exit 1; }
  block="$(rules_block)"
  upsert "$proj/AGENTS.md" "$block"
  upsert "$proj/GEMINI.md" "$block"
  upsert "$proj/.github/copilot-instructions.md" "$block"
  mkdir -p "$proj/.cursor/rules"
  printf -- '---\ndescription: Skills de Aspel\nalwaysApply: true\n---\n\n%s\n' "$block" > "$proj/.cursor/rules/aspel.mdc"
  echo "  escrito: $proj/.cursor/rules/aspel.mdc"
}

case "${1:-}" in
  "")
    usage ;;
  --rules)
    [ $# -eq 2 ] || usage
    echo "[reglas]"; rules_mode "$2" ;;
  all)
    [ $# -eq 1 ] || usage
    for agent in claude codex opencode agents; do
      echo "[$agent]"; install_to "$(target_dir "$agent")"
    done ;;
  claude|codex|opencode|agents)
    [ $# -eq 1 ] || usage
    echo "[$1]"; install_to "$(target_dir "$1")" ;;
  *)
    [ $# -eq 1 ] || usage
    echo "[ruta personalizada]"; install_to "$(target_dir "$1")" ;;
esac
