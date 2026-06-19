#!/usr/bin/env sh
set -eu

PACK_DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
TARGET_DIR=$(pwd)
SKILL_SRC="$PACK_DIR/skills"
SKILL_DST="$TARGET_DIR/.agents/skills"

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

copy_file_no_overwrite "$PACK_DIR/CLAUDE.template.md" "$TARGET_DIR/CLAUDE.md" "CLAUDE.md"
copy_file_no_overwrite "$PACK_DIR/templates/PROJECT_CONTEXT.template.md" "$TARGET_DIR/PROJECT_CONTEXT.md" "PROJECT_CONTEXT.md"

printf 'Robotics Claude Code skill pack install complete.\n'
printf '\nInstalled:%s\n' "${installed:- none}"
printf '\nSkipped:%s\n' "${skipped:- none}"
printf '\nRecommended next steps:\n'
printf '%s\n' '- Review CLAUDE.md and customize for this project.'
printf '%s\n' '- Ask Claude to use project-onboarding skill to inspect repo and populate PROJECT_CONTEXT.md.'
printf '%s\n' '- Skills auto-activate based on context. You can also reference by name: "use the ros-topic-debugging skill".'
