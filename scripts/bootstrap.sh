#!/usr/bin/env bash
set -euo pipefail

# Bootstrap AIDLC motor into a target project.
# Usage:
#   ./scripts/bootstrap.sh /path/to/project [aidlc-root]
# Example:
#   ./scripts/bootstrap.sh ../my-project architecture-inception/aidlc

SOURCE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TARGET_PROJECT="${1:-}"
AIDLC_ROOT="${2:-architecture-inception/aidlc}"
SPACE_NAME="${AIDLC_SPACE:-default}"

if [ -z "$TARGET_PROJECT" ]; then
  echo "Uso: $0 /ruta/al/proyecto [aidlc-root]" >&2
  exit 1
fi

if [ ! -d "$TARGET_PROJECT" ]; then
  echo "No existe el proyecto destino: $TARGET_PROJECT" >&2
  exit 1
fi

TARGET_AIDLC="$TARGET_PROJECT/$AIDLC_ROOT"
TARGET_SPACE="$TARGET_AIDLC/spaces/$SPACE_NAME"

echo "Source : $SOURCE_DIR"
echo "Target : $TARGET_AIDLC"
echo "Space  : $SPACE_NAME"

mkdir -p "$TARGET_AIDLC" "$TARGET_SPACE/memory" "$TARGET_SPACE/intents"

copy_dir() {
  local src="$1" dst="$2"
  if [ -e "$dst" ]; then
    echo "skip   $dst (ya existe)"
    return
  fi
  mkdir -p "$(dirname "$dst")"
  rsync -a --exclude 'node_modules' --exclude 'dist' --exclude '.angular' "$src/" "$dst/"
  echo "copy   $dst"
}

copy_dir "$SOURCE_DIR/engine" "$TARGET_AIDLC/engine"
copy_dir "$SOURCE_DIR/dashboard" "$TARGET_AIDLC/dashboard"

# Memory templates (no overwrite)
mkdir -p "$TARGET_SPACE/memory/phases" "$TARGET_SPACE/memory/schemas"
for f in "$SOURCE_DIR"/templates/space/memory/phases/*; do
  base="$(basename "$f")"
  if [ ! -e "$TARGET_SPACE/memory/phases/$base" ]; then cp "$f" "$TARGET_SPACE/memory/phases/$base"; echo "copy   $TARGET_SPACE/memory/phases/$base"; else echo "skip   $TARGET_SPACE/memory/phases/$base"; fi
done
for f in "$SOURCE_DIR"/templates/space/memory/schemas/*; do
  base="$(basename "$f")"
  if [ ! -e "$TARGET_SPACE/memory/schemas/$base" ]; then cp "$f" "$TARGET_SPACE/memory/schemas/$base"; echo "copy   $TARGET_SPACE/memory/schemas/$base"; else echo "skip   $TARGET_SPACE/memory/schemas/$base"; fi
done
for f in README.md project-profile.md; do
  if [ ! -e "$TARGET_SPACE/memory/$f" ]; then cp "$SOURCE_DIR/templates/space/memory/$f" "$TARGET_SPACE/memory/$f"; echo "copy   $TARGET_SPACE/memory/$f"; else echo "skip   $TARGET_SPACE/memory/$f"; fi
done

[ -e "$TARGET_SPACE/intents/.gitkeep" ] || { touch "$TARGET_SPACE/intents/.gitkeep"; echo "copy   $TARGET_SPACE/intents/.gitkeep"; }

# AGENTS.md: only if missing
if [ ! -e "$TARGET_PROJECT/AGENTS.md" ]; then
  cp "$SOURCE_DIR/AGENTS.md" "$TARGET_PROJECT/AGENTS.md"
  echo "copy   $TARGET_PROJECT/AGENTS.md (plantilla base, revisar y adaptar)"
else
  echo "skip   $TARGET_PROJECT/AGENTS.md (ya existe)"
fi

echo
echo "Listo. Siguientes pasos:"
echo "  1) Revisa $TARGET_PROJECT/AGENTS.md y $TARGET_SPACE/memory/project-profile.md"
echo "  2) Ejecuta /onboarding en el proyecto destino para completar el perfil"
echo "  3) Crea el primer intent con /intent"
