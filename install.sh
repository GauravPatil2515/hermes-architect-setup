#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE_NAME="${HERMES_PROFILE_NAME:-architect}"
PROFILE_DIR="$HOME/.hermes/profiles/$PROFILE_NAME"
INSTALL_SKILLS=true
PROJECT_DIR=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --profile)
      PROFILE_NAME="$2"
      PROFILE_DIR="$HOME/.hermes/profiles/$PROFILE_NAME"
      shift 2
      ;;
    --project)
      PROJECT_DIR="$2"
      shift 2
      ;;
    --skip-skills)
      INSTALL_SKILLS=false
      shift
      ;;
    -h|--help)
      cat <<EOF
Usage: ./install.sh [options]

Options:
  --profile NAME    Hermes profile name (default: architect)
  --project PATH    Also copy templates/AGENTS.md into PATH/AGENTS.md
  --skip-skills     Skip installing global skills via npx skills add
  -h, --help        Show this help
EOF
      exit 0
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

command -v hermes >/dev/null 2>&1 || { echo "Error: 'hermes' CLI not found in PATH." >&2; exit 1; }

if [[ ! -d "$PROFILE_DIR" ]]; then
  echo "Creating Hermes profile '$PROFILE_NAME'..."
  hermes profile create "$PROFILE_NAME" --clone --description "Claude Sonnet parent orchestrator + Nemotron 3.5 Super VL (Kilo) worker delegation"
else
  echo "Profile '$PROFILE_NAME' already exists at $PROFILE_DIR"
fi

echo "Installing config.yaml -> $PROFILE_DIR/config.yaml"
cp "$REPO_DIR/config/config.yaml" "$PROFILE_DIR/config.yaml"

if [[ ! -f "$PROFILE_DIR/.env" ]]; then
  cp "$REPO_DIR/config/.env.example" "$PROFILE_DIR/.env"
  echo "Created $PROFILE_DIR/.env from template — add your ANTHROPIC_API_KEY and KILOCODE_API_KEY."
else
  grep -q '^KILOCODE_BASE_URL=' "$PROFILE_DIR/.env" || printf '\nKILOCODE_BASE_URL=https://api.kilo.ai/api/gateway\n' >> "$PROFILE_DIR/.env"
fi

echo "Installing custom skills (backend-fastapi-pg, obsidian-vault-cache)..."
mkdir -p "$PROFILE_DIR/skills/backend-fastapi-pg" "$PROFILE_DIR/skills/obsidian-vault-cache"
cp "$REPO_DIR/skills/backend-fastapi-pg/SKILL.md" "$PROFILE_DIR/skills/backend-fastapi-pg/SKILL.md"
cp "$REPO_DIR/skills/obsidian-vault-cache/SKILL.md" "$PROFILE_DIR/skills/obsidian-vault-cache/SKILL.md"

if [[ "$INSTALL_SKILLS" == true ]]; then
  if command -v npx >/dev/null 2>&1; then
    echo "Installing universal skills pack via npx skills add..."
    for pkg in \
      "JuliusBrussee/caveman" \
      "forrestchang/andrej-karpathy-skills" \
      "mksglu/context-mode" \
      "mattpocock/skills" \
      "https://github.com/anthropics/skills --skill frontend-design" \
      "vercel-labs/agent-skills" \
      "https://github.com/anthropics/skills --skill webapp-testing" \
      "trailofbits/skills" \
      "addyosmani/agent-skills"
    do
      npx --yes skills add $pkg -g -y >/dev/null || echo "Warning: failed to install $pkg"
    done
  else
    echo "Warning: npx not found; skipping global skills pack."
  fi
fi

if [[ -n "$PROJECT_DIR" ]]; then
  echo "Copying AGENTS.md -> $PROJECT_DIR/AGENTS.md"
  cp "$REPO_DIR/templates/AGENTS.md" "$PROJECT_DIR/AGENTS.md"
fi

echo ""
echo "Done! Verify with:"
echo "  $PROFILE_NAME doctor"
echo "  $PROFILE_NAME prompt-size"
