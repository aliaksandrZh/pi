#!/usr/bin/env bash
# Manage Pi skills: enable/disable skills in PI_SETTINGS by name, by plugin
# (<plugin>:*), or by any path on disk; the skills repo (PI_SKILLS_REPO, or
# auto-detected from enabled skills) is only used for name lookup and update.
# Usage:
#   pi-skills.sh add <name|path...> — enable by skill name (optimizing-ef-core-queries),
#                                     whole plugin: <plugin>:*,
#                                     or by path: a skill dir, its SKILL.md, or a plugin dir:
#                                     pi-skills.sh add /path/to/<plugin>/skills/<skill>
#   pi-skills.sh remove <name|path…> — disable skills/plugins (names, plugin:*, or paths)
#   pi-skills.sh update             — git pull the skills repository
# After add/remove: restart pi or run /reload.
# (For the binlog MCP the MSBuild skills expect: pi mcp add binlog -- dotnet dnx Microsoft.AITools.BinlogMcp --yes --prerelease)

set -euo pipefail

export PI_SETTINGS="${PI_SETTINGS:-$HOME/.pi/agent/settings.json}"

# The skills-repo checkout is never hardcoded: set PI_SKILLS_REPO, or it is
# auto-detected from the paths already stored in the settings (see below).
# It is only needed for name lookup and update.
REPO="${PI_SKILLS_REPO:-}"
SKILLS_ROOT=""

# --- helpers ---------------------------------------------------------------

skills_entries_expanded() {
  python3 -c '
import json, os
p = os.path.expanduser(os.environ["PI_SETTINGS"])
s = json.load(open(p)) if os.path.exists(p) else {}
[print(os.path.expanduser(x)) for x in s.get("skills", []) if x]'
}

detect_skills_root() {
  # Infer the repo root (<root>/plugins/...) from enabled skills in the settings
  local e root
  while IFS= read -r e; do
    case "$e" in
      */plugins/*/skills/*)
        root="${e%/plugins/*}"
        if [ "$root" != "$e" ] && [ -d "$root/plugins" ]; then
          printf '%s\n' "$root"; return 0
        fi
        ;;
    esac
  done < <(skills_entries_expanded)
  return 1
}

require_repo() {
  # Name-based and plugin-based lookup need the skills repo checkout
  if [ -z "$SKILLS_ROOT" ]; then
    echo "Skills repo location unknown (set PI_SKILLS_REPO)." >&2
    echo "Tip: enable one skill from the repo by path first, or use full paths." >&2
    exit 1
  fi
}

resolve_to_dirs() {
  # input: skill name | plugin_name:* (whole plugin) | path to a skill dir
  #        (absolute, relative, or ~-prefixed; a SKILL.md file path or a
  #        plugin dir containing skills/ is resolved too)
  local entries=() req d
  for req in "$@"; do
    d="${req/#\~/$HOME}"
    if [ -f "$d" ] && [ "$(basename "$d")" = SKILL.md ]; then d="$(dirname "$d")"; fi
    if [ -f "$d/SKILL.md" ]; then            # direct path to a skill dir
      entries+=("$d"); continue
    fi
    if [ -d "$d/skills" ]; then              # path to a plugin dir
      for d in "$d"/skills/*; do entries+=("$d"); done; continue
    fi
    if [[ "$req" == *":"* ]]; then
      require_repo
      local plug="${req%%:*}"
      local dir="$SKILLS_ROOT/$plug"
      if [ ! -d "$dir/skills" ]; then echo "Plugin not found: $plug" >&2; exit 1; fi
      for d in "$dir"/skills/*; do entries+=("$d"); done; continue
    fi
    local found=0
    require_repo
    for d in "$SKILLS_ROOT"/*/skills/"$req"; do
      if [ -f "$d/SKILL.md" ]; then entries+=("$d"); found=1; fi
    done
    if [ "$found" != 1 ]; then echo "Skill not found: $req" >&2; exit 1; fi
  done
  printf '%s\n' "${entries[@]}"
}

# Resolve the skills repo, if any: explicit env var first, then auto-detect
# from the layout of paths already stored in the settings (…/plugins/…/skills/…)
if [ -n "$REPO" ]; then
  SKILLS_ROOT="${REPO%/}/plugins"
else
  REPO="$(detect_skills_root || true)"
  [ -n "$REPO" ] && SKILLS_ROOT="$REPO/plugins"
fi
export SKILLS_ROOT

# --- commands --------------------------------------------------------------

cmd="${1:-}"

case "$cmd" in
  add)
    shift
    [ "$#" -gt 0 ] || { head -13 "$0" >&2; exit 1; }
    resolve_to_dirs "$@" | python3 -c '
import json, os, sys
home = os.path.expanduser("~")
settings = os.path.expanduser(os.environ["PI_SETTINGS"])
s = json.load(open(settings)) if os.path.exists(settings) else {}
skills = s.setdefault("skills", [])
added = []
for p in sys.stdin.read().splitlines():
    if not p:
        continue
    rel = ("~/" + os.path.relpath(p, home)) if p.startswith(home + os.sep) else p
    if rel not in skills:
        skills.append(rel)
        added.append(rel)
json.dump(s, open(settings, "w"), indent=2)
[print("added:", a) for a in added or ["(nothing — already enabled)"]]
'
    echo "Done. Restart pi or run /reload."
    ;;

  remove)
    shift
    [ "$#" -gt 0 ] || { head -13 "$0" >&2; exit 1; }
    for req in "$@"; do
      if out=$( resolve_to_dirs "$req" 2>/dev/null ); then
        [ -n "$out" ] && printf '%s\n' "$out"
      else
        # resolve failed: if it looks like a path (possibly deleted from disk),
        # remove it by its literal path; a plain name stays a hard error
        case "$req" in
          */*|~*) printf '%s\n' "${req/#\~/$HOME}" ;;
          *)
            if [ -z "$SKILLS_ROOT" ]; then require_repo
            else echo "Skill not found: $req" >&2; fi
            exit 1
            ;;
        esac
      fi
    done | python3 -c '
import json, os, sys
settings = os.path.expanduser(os.environ["PI_SETTINGS"])
s = json.load(open(settings)) if os.path.exists(settings) else {}
bad = {os.path.realpath(os.path.expanduser(p)) for p in sys.stdin.read().splitlines() if p}
kept = [x for x in s.get("skills", []) if os.path.realpath(os.path.expanduser(x)) not in bad]
removed = len(s.get("skills", [])) - len(kept)
s["skills"] = kept
json.dump(s, open(settings, "w"), indent=2)
print("removed:", removed, "entries; kept total:", len(kept))
'
    echo "Done. Restart pi or run /reload."
    ;;

  update)
    [ -n "$REPO" ] || { echo "No skills repo configured (PI_SKILLS_REPO) to update." >&2; exit 1; }
    git -C "$REPO" pull --ff-only && echo "Repository updated. Run /reload in pi."
    ;;

  *)
    head -13 "$0" >&2
    exit 1
    ;;
esac
