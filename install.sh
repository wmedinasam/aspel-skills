#!/usr/bin/env bash
# Instala las skills de este repo en el directorio de skills de un agente.
# Uso: ./install.sh <claude|codex|opencode|all|RUTA>
set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

target_dir() {
  case "$1" in
    claude)   echo "${CLAUDE_HOME:-$HOME/.claude}/skills" ;;
    codex)    echo "${CODEX_HOME:-$HOME/.codex}/skills" ;;
    opencode) echo "${XDG_CONFIG_HOME:-$HOME/.config}/opencode/skills" ;;
    *)        echo "$1" ;;
  esac
}

install_to() {
  local dest="$1"
  mkdir -p "$dest"
  for dir in "$REPO"/*/; do
    [ -f "$dir/SKILL.md" ] || continue
    local name; name="$(basename "$dir")"
    rsync -a --delete "$dir" "$dest/$name/"
    echo "  instalada: $name -> $dest/$name"
  done
}

if [ $# -ne 1 ]; then
  echo "Uso: $0 <claude|codex|opencode|all|RUTA>" >&2
  exit 1
fi

case "$1" in
  all)
    for agent in claude codex opencode; do
      echo "[$agent]"; install_to "$(target_dir "$agent")"
    done ;;
  claude|codex|opencode)
    echo "[$1]"; install_to "$(target_dir "$1")" ;;
  *)
    echo "[ruta personalizada]"; install_to "$(target_dir "$1")" ;;
esac
