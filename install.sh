#!/usr/bin/env bash
# Instala las skills de este repo en el directorio de skills de un agente.
# Uso: ./install.sh <claude|codex|opencode|agents|all|RUTA>
# Omite las skills marcadas como borrador (archivo .draft en su carpeta).
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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
  local dest="$1"
  mkdir -p "$dest"
  for dir in "$REPO"/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    if [ -f "$dir/.draft" ]; then
      echo "  omitida (borrador): $(basename "$dir")"
      continue
    fi
    local name; name="$(basename "$dir")"
    copy_dir "$dir" "$dest/$name/"
    echo "  instalada: $name -> $dest/$name"
  done
}

if [ $# -ne 1 ]; then
  echo "Uso: $0 <claude|codex|opencode|agents|all|RUTA>" >&2
  exit 1
fi

case "$1" in
  all)
    for agent in claude codex opencode agents; do
      echo "[$agent]"; install_to "$(target_dir "$agent")"
    done ;;
  claude|codex|opencode|agents)
    echo "[$1]"; install_to "$(target_dir "$1")" ;;
  *)
    echo "[ruta personalizada]"; install_to "$(target_dir "$1")" ;;
esac
