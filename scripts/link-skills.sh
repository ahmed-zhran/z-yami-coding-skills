#!/usr/bin/env bash
set -euo pipefail

# NOTE: This is a dev-only script, intended for use by maintainers of this repo.
# It is not a supported installer. Modifications to it, or requests for
# modifications, will not be approved.
#
# Opt-in only. Never run this as a default after adding or renaming a skill.
# Skills are project/repo-scoped; flooding ~/.claude/skills or ~/.agents/skills
# is not the package workflow.
#
# Links all skills in the repository into the local skill directories used by
# each agent harness for live author testing:
#   - ~/.claude/skills: Claude Code
#   - ~/.agents/skills: Codex and other Agent Skills-compatible harnesses
# Consumer updates use the published remote via /sync-skills (plugin or
# skills.sh). That skill refuses this symlink shape and will not git pull here.

opted_in=0
for arg in "$@"; do
  case "$arg" in
    --i-mean-it) opted_in=1 ;;
    -h|--help)
      cat <<'EOF'
Usage: YAMI_LINK_SKILLS=1 scripts/link-skills.sh
   or: scripts/link-skills.sh --i-mean-it

Opt-in author-link testing only. Symlinks skills into ~/.claude/skills and
~/.agents/skills. Not a consumer install; do not run after skill add/rename
unless you explicitly want global links.
EOF
      exit 0
      ;;
    *)
      echo "error: unknown argument: $arg" >&2
      echo "Opt in with YAMI_LINK_SKILLS=1 or --i-mean-it (see --help)." >&2
      exit 1
      ;;
  esac
done

if [ "${YAMI_LINK_SKILLS:-}" = "1" ]; then
  opted_in=1
fi

if [ "$opted_in" -ne 1 ]; then
  echo "refused: link-skills.sh is opt-in author testing only; it must not flood global skill dirs by default." >&2
  echo "To run deliberately: YAMI_LINK_SKILLS=1 $0" >&2
  echo "                 or: $0 --i-mean-it" >&2
  exit 1
fi

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DESTS=("$HOME/.claude/skills" "$HOME/.agents/skills")

# Collect the repo's skills once, link into every destination. `deprecated/`
# is retired, and `misc/` is kept around but rarely used and not promoted (see
# each bucket's own README): neither belongs in a daily-driver skill
# directory, so both are skipped here, same as everywhere else non-promoted
# skills are kept out. `in-progress/` IS still linked: it's public on purpose,
# feedback wanted, and this local install is exactly where that feedback loop
# runs.
names=()
srcs=()
while IFS= read -r -d '' skill_md; do
  src="$(dirname "$skill_md")"
  names+=("$(basename "$src")")
  srcs+=("$src")
done < <(find "$REPO/skills" -name SKILL.md -not -path '*/node_modules/*' -not -path '*/deprecated/*' -not -path '*/misc/*' -print0)

for DEST in "${DESTS[@]}"; do
  # If $DEST is a symlink that resolves into this repo, we'd end up writing the
  # per-skill symlinks back into the repo's own skills/ tree. Detect and bail
  # out instead of polluting the working copy.
  if [ -L "$DEST" ]; then
    resolved="$(readlink -f "$DEST")"
    case "$resolved" in
      "$REPO"|"$REPO"/*)
        echo "error: $DEST is a symlink into this repo ($resolved)." >&2
        echo "Remove it (rm \"$DEST\") and re-run; the script will recreate it as a real dir." >&2
        exit 1
        ;;
    esac
  fi

  mkdir -p "$DEST"

  for i in "${!names[@]}"; do
    name="${names[$i]}"
    src="${srcs[$i]}"
    target="$DEST/$name"

    if [ -e "$target" ] && [ ! -L "$target" ]; then
      rm -rf "$target"
    fi

    ln -sfn "$src" "$target"
    echo "linked $name -> $src ($DEST)"
  done
done
