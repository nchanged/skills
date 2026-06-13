#!/usr/bin/env bash
set -euo pipefail

# install.sh — Installs Go review skills/workflows into project-local or global environments.

TARGET="antigravity"
DRY_RUN=false
DEST_DIR=""

show_help() {
    echo "Usage: ./install.sh [options]"
    echo "Options:"
    echo "  -t, --target <antigravity|claude>  Set installation target (default: antigravity)"
    echo "  -d, --dry-run                      Preview files to be installed without copying"
    echo "  -p, --path <path>                  Specify target project directory (default: current directory)"
    echo "  -h, --help                         Show this help message"
}

# Parse options
while [[ $# -gt 0 ]]; do
    case "$1" in
        -t|--target)
            TARGET="$2"
            shift 2
            ;;
        -d|--dry-run)
            DRY_RUN=true
            shift
            ;;
        -p|--path)
            DEST_DIR="$2"
            shift 2
            ;;
        -h|--help)
            show_help
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            show_help
            exit 1
            ;;
    esac
done

# Resolve source directory
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Resolve destination directory
if [[ -z "$DEST_DIR" ]]; then
    if [[ "$TARGET" == "claude" ]]; then
        DEST_DIR="$HOME/.claude"
    else
        DEST_DIR="$(pwd)"
    fi
fi

echo "Installing to target: $TARGET"
echo "Destination directory: $DEST_DIR"

if [[ "$TARGET" == "antigravity" ]]; then
    SKILLS_DEST="$DEST_DIR/.agent/skills"
    WORKFLOWS_DEST="$DEST_DIR/.agent/workflows"
elif [[ "$TARGET" == "claude" ]]; then
    SKILLS_DEST="$DEST_DIR/skills/ecc"
    WORKFLOWS_DEST="$DEST_DIR/commands"
else
    echo "Error: unsupported target '$TARGET'"
    exit 1
fi

if [[ "$DRY_RUN" == "true" ]]; then
    echo "[DRY RUN] Would create directory: $SKILLS_DEST"
    echo "[DRY RUN] Would create directory: $WORKFLOWS_DEST"
    for file in "$SRC_DIR"/agents/*.md; do
        basename=$(basename "$file")
        echo "[DRY RUN] Would copy $file -> $SKILLS_DEST/$basename"
    done
    for file in "$SRC_DIR"/commands/*.md; do
        basename=$(basename "$file")
        echo "[DRY RUN] Would copy $file -> $WORKFLOWS_DEST/$basename"
    done
else
    mkdir -p "$SKILLS_DEST"
    mkdir -p "$WORKFLOWS_DEST"
    
    echo "Copying agents/skills..."
    for file in "$SRC_DIR"/agents/*.md; do
        cp "$file" "$SKILLS_DEST/"
        echo "  Installed $(basename "$file")"
    done
    
    echo "Copying commands/workflows..."
    for file in "$SRC_DIR"/commands/*.md; do
        cp "$file" "$WORKFLOWS_DEST/"
        echo "  Installed $(basename "$file")"
    done
    
    echo "Successfully installed Go Review skills!"
fi
