#!/usr/bin/env sh
set -eu

PACK_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TARGET_DIR=$(pwd)
SKILL_SRC="$PACK_DIR/skills"
CLAUDE_DIR="$TARGET_DIR/.claude"
SKILL_DST="$CLAUDE_DIR/skills"
LEGACY_SKILL_DST="$TARGET_DIR/.agents/skills"

if [ "$TARGET_DIR" = "$PACK_DIR" ]; then
  printf '%s\n' "Error: run this installer from the target repository root, not from inside the skill pack."
  printf '%s\n' "Example:"
  printf '%s\n' "  cd /path/to/robotics-project"
  printf '%s\n' "  $PACK_DIR/install.sh"
  exit 1
fi

installed=""
skipped=""

append_installed() {
  installed="${installed}
- $1"
}

append_skipped() {
  skipped="${skipped}
- $1"
}

confirm_overwrite() {
  path="$1"
  printf '%s already exists. Overwrite? [y/N] ' "$path"
  read ans || ans=""
  case "$ans" in
    y|Y|yes|YES) return 0 ;;
    *) return 1 ;;
  esac
}

merge_settings() {
  if command -v python3 >/dev/null 2>&1; then
    python3 - "$1" "$2" <<'PY'
import json, sys

settings_path, template_path = sys.argv[1], sys.argv[2]
with open(settings_path) as f:
    settings = json.load(f)
with open(template_path) as f:
    template = json.load(f)

entries = settings.setdefault("hooks", {}).setdefault("PreToolUse", [])
entries.extend(template["hooks"]["PreToolUse"])

with open(settings_path, "w") as f:
    json.dump(settings, f, indent=2)
    f.write("\n")
PY
  elif command -v jq >/dev/null 2>&1; then
    jq --slurpfile add "$2" \
      '.hooks.PreToolUse = ((.hooks.PreToolUse // []) + $add[0].hooks.PreToolUse)' \
      "$1" > "$1.tmp" && mv "$1.tmp" "$1"
  else
    return 1
  fi
}

copy_file_no_overwrite() {
  src="$1"
  dst="$2"
  label="$3"
  if [ -e "$dst" ]; then
    append_skipped "skipped existing $label: $dst"
  else
    cp "$src" "$dst"
    append_installed "installed $label: $dst"
  fi
}

mkdir -p "$SKILL_DST"

for skill_dir in "$SKILL_SRC"/*; do
  [ -d "$skill_dir" ] || continue
  name=$(basename "$skill_dir")
  skill_md="$skill_dir/SKILL.md"
  [ -f "$skill_md" ] || continue
  dst="$SKILL_DST/$name"
  if [ -e "$dst" ]; then
    if confirm_overwrite "$dst"; then
      rm -rf "$dst"
      cp -R "$skill_dir" "$dst"
      append_installed "overwritten skill: $dst"
    else
      append_skipped "skipped existing skill: $dst"
    fi
  else
    cp -R "$skill_dir" "$dst"
    append_installed "installed skill: $dst"
  fi
done

if [ -d "$LEGACY_SKILL_DST" ]; then
  append_skipped "legacy install found at $LEGACY_SKILL_DST — remove it so skills are not loaded twice: rm -rf $LEGACY_SKILL_DST"
fi

copy_file_no_overwrite "$PACK_DIR/CLAUDE.template.md" "$TARGET_DIR/CLAUDE.md" "CLAUDE.md"
copy_file_no_overwrite "$PACK_DIR/templates/PROJECT_CONTEXT.template.md" "$TARGET_DIR/PROJECT_CONTEXT.md" "PROJECT_CONTEXT.md"

# manual-build-handoff enforcement hook

HOOK_DST="$CLAUDE_DIR/hooks"
SETTINGS="$CLAUDE_DIR/settings.json"
HOOK_TEMPLATE="$PACK_DIR/hooks/settings.hook.json"

mkdir -p "$HOOK_DST"

cp "$PACK_DIR/hooks/block-build.sh" "$HOOK_DST/block-build.sh"
chmod +x "$HOOK_DST/block-build.sh"
append_installed "installed hook script: $HOOK_DST/block-build.sh"

if [ ! -f "$SETTINGS" ]; then
  cp "$HOOK_TEMPLATE" "$SETTINGS"
  append_installed "installed hook config: $SETTINGS"
elif grep -q 'block-build.sh' "$SETTINGS"; then
  append_skipped "hook already configured: $SETTINGS"
else
  cp "$SETTINGS" "$SETTINGS.bak"
  if merge_settings "$SETTINGS" "$HOOK_TEMPLATE"; then
    append_installed "merged hook into $SETTINGS (backup: $SETTINGS.bak)"
  else
    mv "$SETTINGS.bak" "$SETTINGS"
    append_skipped "could not merge hook into $SETTINGS — add the PreToolUse entry manually from $HOOK_TEMPLATE"
  fi
fi

printf 'Robotics Claude Code skill pack install complete.\n'
printf '\nInstalled:%s\n' "${installed:- none}"
printf '\nSkipped:%s\n' "${skipped:- none}"
printf '\nRecommended next steps:\n'
printf '%s\n' '- Review CLAUDE.md and customize for this project.'
printf '%s\n' '- Ask Claude to use project-onboarding skill to inspect repo and populate PROJECT_CONTEXT.md.'
printf '%s\n' '- Skills live in .claude/skills/ and auto-activate based on context. You can also reference by name: "use the ros-topic-debugging skill", or invoke one with /<skill-name>.'
printf '%s\n' '- Build/install/launch commands are now blocked by .claude/hooks/block-build.sh — Claude hands them to you to run instead. Restart Claude Code to load the hook.'
