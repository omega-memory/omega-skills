#!/usr/bin/env bash
set -euo pipefail

SKILLS_DIR="$HOME/.claude/skills"
REPO_URL="https://github.com/omega-memory/omega-skills.git"
TEMP_DIR=$(mktemp -d)

ALL_SKILLS=(
  session-focus
  refactoring
  security-audit
  qa-test-design
  performance
  architecture
  debugging-triage
  post-incident
)

cleanup() {
  rm -rf "$TEMP_DIR"
}
trap cleanup EXIT

echo "OMEGA Skills Installer"
echo "======================"
echo ""

# Clone repo
echo "Fetching skills..."
git clone --quiet --depth 1 "$REPO_URL" "$TEMP_DIR/omega-skills"

# Create skills directory if needed
mkdir -p "$SKILLS_DIR"

# Determine which skills to install
if [ $# -gt 0 ]; then
  SELECTED_SKILLS=("$@")
else
  SELECTED_SKILLS=("${ALL_SKILLS[@]}")
fi

# Install
installed=0
for skill in "${SELECTED_SKILLS[@]}"; do
  src="$TEMP_DIR/omega-skills/skills/$skill"
  if [ -d "$src" ]; then
    cp -r "$src" "$SKILLS_DIR/"
    echo "  Installed: $skill"
    installed=$((installed + 1))
  else
    echo "  Skipped (not found): $skill"
  fi
done

echo ""
echo "$installed skill(s) installed to $SKILLS_DIR"
echo ""
echo "Claude Code will automatically discover these skills."
echo "Invoke them by name: /session-focus, /refactoring, etc."
echo ""
echo "---"
echo "These skills work standalone. For persistent memory across sessions,"
echo "check out OMEGA Memory: https://github.com/omega-memory/omega-memory"
