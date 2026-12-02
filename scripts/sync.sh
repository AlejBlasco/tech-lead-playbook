#!/usr/bin/env bash
#
# Copy the playbook templates into another repository.
#
# Usage: scripts/sync.sh <target-repo-path> [--dry-run] [--force] [--github-only]
#
#   --dry-run      Show what would happen. Change nothing.
#   --force        Overwrite files that already exist in the target.
#   --github-only  Copy only the files that land under .github/ (the four issue
#                  forms and the pull request template). Skips docs/adr/template.md
#                  and docs/milestone-plan.md. Use it for an account-level
#                  .github repository.
#
# Without --force, a file that already exists in the target is never touched.
# Real ADRs (docs/adr/NNNN-*.md) are never touched: the only file written under
# docs/adr/ is template.md.

set -euo pipefail

usage() {
  echo "Usage: $0 <target-repo-path> [--dry-run] [--force] [--github-only]" >&2
}

target=""
dry_run=false
force=false
github_only=false

for arg in "$@"; do
  case "$arg" in
    --dry-run) dry_run=true ;;
    --force) force=true ;;
    --github-only) github_only=true ;;
    -h | --help)
      usage
      exit 0
      ;;
    -*)
      echo "Unknown option: $arg" >&2
      usage
      exit 2
      ;;
    *)
      if [ -n "$target" ]; then
        echo "Only one target path is allowed." >&2
        usage
        exit 2
      fi
      target="$arg"
      ;;
  esac
done

if [ -z "$target" ]; then
  usage
  exit 2
fi

if [ ! -d "$target" ]; then
  echo "Target is not a directory: $target" >&2
  exit 1
fi

source_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
target_root="$(cd "$target" && pwd -P)"

# Running the script against the playbook itself is how .github/pull_request_template.md is produced.
self_target=false
if [ "$source_root" = "$target_root" ]; then
  self_target=true
fi

copied=0
skipped=0

# copy_file <source relative path> <destination relative path> [skip-when-self-target]
copy_file() {
  local src="$source_root/$1"
  local dst="$target_root/$2"
  local only_elsewhere="${3:-}"

  if [ ! -f "$src" ]; then
    echo "error:   missing source file $1" >&2
    exit 1
  fi

  if [ "$only_elsewhere" = "skip-when-self-target" ] && [ "$self_target" = true ]; then
    echo "skipped: $2 (the target is the playbook itself, and $1 already lives here)"
    skipped=$((skipped + 1))
    return
  fi

  if [ -e "$dst" ] && [ "$src" -ef "$dst" ]; then
    echo "skipped: $2 (source and destination are the same file)"
    skipped=$((skipped + 1))
    return
  fi

  local action="copy"
  local done_word="copied:"
  if [ -e "$dst" ]; then
    if cmp -s "$src" "$dst"; then
      echo "skipped: $2 (already identical)"
      skipped=$((skipped + 1))
      return
    fi
    if [ "$force" != true ]; then
      echo "skipped: $2 (exists, use --force to overwrite)"
      skipped=$((skipped + 1))
      return
    fi
    action="replace"
    done_word="replaced:"
  fi

  if [ "$dry_run" = true ]; then
    echo "would $action: $1 -> $2"
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    echo "$done_word $1 -> $2"
  fi
  copied=$((copied + 1))
}

if [ "$dry_run" = true ]; then
  echo "Dry run: nothing will be changed."
fi
echo "Source: $source_root"
echo "Target: $target_root"
echo

for form in bug.yml config.yml debt.yml feature.yml; do
  copy_file ".github/ISSUE_TEMPLATE/$form" ".github/ISSUE_TEMPLATE/$form"
done

copy_file "templates/pull-request-template.md" ".github/pull_request_template.md"
if [ "$github_only" != true ]; then
  copy_file "templates/adr-template.md" "docs/adr/template.md" "skip-when-self-target"
  copy_file "templates/milestone-plan.md" "docs/milestone-plan.md" "skip-when-self-target"
fi

echo
if [ "$dry_run" = true ]; then
  echo "Dry run finished: $copied would be written, $skipped skipped."
else
  echo "Done: $copied written, $skipped skipped."
fi
