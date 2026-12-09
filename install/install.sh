#!/usr/bin/env bash
# Installs the shared agent docs of this repository into a project.
#
# Usage: install/install.sh [PROJECT_DIR]
#
# Reads PROJECT_DIR/.agent-config.yaml (see templates/agent-config.yaml), then for each agent:
#   - writes the generated block (header, instructions, Project facts table) into its entry file,
#     replacing an existing block between the markers and keeping the rest of the file
#   - copies the selected skills into its skills directory, replacing each skill directory
#
# Placeholders are not substituted: agents resolve `{key}` through the Project facts table.
# Before writing anything, every `{key}` outside fenced code blocks must have a value in `facts`;
# keys missing inside fenced code blocks only produce a warning, since code may use braces itself.
set -euo pipefail

readonly BEGIN_MARKER='<!-- agent-config:begin -->'
readonly END_MARKER='<!-- agent-config:end -->'
readonly NAME_PATTERN='^[a-z0-9][a-z0-9_-]*$'

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
project_dir=$(cd "${1:-.}" && pwd)
config="$project_dir/.agent-config.yaml"

die() { printf 'error: %s\n' "$*" >&2; exit 1; }
warn() { printf 'warning: %s\n' "$*" >&2; }

[[ -f "$config" ]] || die "$config not found (copy templates/agent-config.yaml to start)"

# Parses the restricted YAML subset described in templates/agent-config.yaml into
# tab-separated records: "list<TAB>NAME<TAB>ITEM", "has<TAB>NAME" and "fact<TAB>KEY<TAB>VALUE".
parse_config() {
  awk '
    function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t]+$/, "", s); return s }
    function unquote(s) {
      if (s ~ /^".*"$/ || s ~ /^\047.*\047$/) s = substr(s, 2, length(s) - 2)
      return s
    }
    function fail(msg) { printf "error: %s line %d: %s\n", FILENAME, NR, msg > "/dev/stderr"; failed = 1; exit 1 }
    { sub(/\r$/, "") }
    /^[ \t]*(#|$)/ { next }
    /^[A-Za-z_]+:/ {
      section = ""
      key = $0; sub(/:.*/, "", key)
      val = $0; sub(/^[^:]*:/, "", val); val = trim(val)
      if (key == "facts") {
        if (val != "") fail("facts must be a mapping on the following lines")
        section = "facts"; next
      }
      if (key == "agents" || key == "skills" || key == "instructions") {
        if (val !~ /^\[.*\]$/) fail(key " must be an inline list such as [a, b]")
        print "has\t" key
        n = split(substr(val, 2, length(val) - 2), items, ",")
        for (i = 1; i <= n; i++) {
          item = unquote(trim(items[i]))
          if (item != "") print "list\t" key "\t" item
        }
        next
      }
      fail("unknown key: " key)
    }
    section == "facts" && /^  [a-z][a-z0-9_]*:/ {
      key = $0; sub(/:.*/, "", key); key = trim(key)
      val = $0; sub(/^[^:]*:/, "", val)
      print "fact\t" key "\t" unquote(trim(val))
      next
    }
    { fail("unsupported line: " $0) }
    END { if (failed) exit 1 }
  ' "$config"
}

agents=() skills=() instructions=()
has_instructions=false
declare -A facts=()
fact_keys=()
records=$(parse_config) || exit 1
while IFS=$'\t' read -r kind name value; do
  case "$kind" in
    has) [[ "$name" == instructions ]] && has_instructions=true ;;
    list)
      [[ "$value" =~ $NAME_PATTERN ]] || die "invalid name in $name: $value"
      case "$name" in
        agents) agents+=("$value") ;;
        skills) skills+=("$value") ;;
        instructions) instructions+=("$value") ;;
      esac
      ;;
    fact)
      [[ -v "facts[$name]" ]] || fact_keys+=("$name")
      facts[$name]=$value
      ;;
  esac
done <<<"$records"

((${#agents[@]} > 0)) || die "agents must list at least one agent"
if ! $has_instructions; then
  for f in "$repo_root"/instructions/*.md; do instructions+=("$(basename "$f" .md)"); done
fi

for a in "${agents[@]}"; do
  [[ -f "$repo_root/agents/$a/agent.conf" ]] || die "unknown agent: $a"
done
for s in "${skills[@]}"; do
  [[ -f "$repo_root/skills/$s/SKILL.md" ]] || die "unknown skill: $s"
done
for i in "${instructions[@]}"; do
  [[ -f "$repo_root/instructions/$i.md" ]] || die "unknown instruction: $i"
done

# Prints "in|out<TAB>KEY<TAB>FILE:LINE" for each `{key}`, where in/out tells whether it is
# inside a fenced code block.
scan_placeholders() {
  awk '
    FNR == 1 { fenced = 0 }
    /^[ \t]*(```|~~~)/ { fenced = !fenced; next }
    {
      line = $0
      while (match(line, /\{[a-z][a-z0-9_]*\}/)) {
        printf "%s\t%s\t%s:%d\n", (fenced ? "in" : "out"), substr(line, RSTART + 1, RLENGTH - 2), FILENAME, FNR
        line = substr(line, RSTART + RLENGTH)
      }
    }
  ' "$@"
}

sources=()
for a in "${agents[@]}"; do
  [[ -f "$repo_root/agents/$a/header.md" ]] && sources+=("$repo_root/agents/$a/header.md")
done
for i in "${instructions[@]}"; do sources+=("$repo_root/instructions/$i.md"); done
for s in "${skills[@]}"; do
  while IFS= read -r f; do sources+=("$f"); done < <(find "$repo_root/skills/$s" -type f -name '*.md' | sort)
done

missing=false
while IFS=$'\t' read -r where key location; do
  [[ -z "$key" || -v "facts[$key]" ]] && continue
  location=${location#"$repo_root/"}
  if [[ "$where" == out ]]; then
    printf 'error: %s: no value for {%s} in facts\n' "$location" "$key" >&2
    missing=true
  else
    warn "$location: no value for {$key} in facts (inside a code block)"
  fi
done < <(scan_placeholders "${sources[@]}")
$missing && exit 1

# Prints a markdown file with every heading outside fenced code blocks demoted by one level.
demote_headings() {
  awk '
    /^[ \t]*(```|~~~)/ { fenced = !fenced }
    !fenced && /^#+ / { $0 = "#" $0 }
    { print }
  ' "$1"
}

# Prints the generated block for agent $1.
render_block() {
  local agent=$1 header="$repo_root/agents/$1/header.md" key value
  echo "$BEGIN_MARKER"
  echo '<!-- このブロックは docs_skills の install が生成する。値は .agent-config.yaml を直し、install をやり直す -->'
  echo
  if [[ -f "$header" ]]; then cat "$header"; echo; fi
  for i in "${instructions[@]}"; do
    demote_headings "$repo_root/instructions/$i.md"
    echo
  done
  echo '## Project facts'
  echo
  echo '本文と skills の中の `{key}` は、次の表の値に読み替える。'
  echo
  echo '| key | 値 |'
  echo '| --- | --- |'
  for key in "${fact_keys[@]}"; do
    value=${facts[$key]//|/\\|}
    printf '| `%s` | %s |\n' "$key" "$value"
  done
  echo "$END_MARKER"
}

# Writes block file $2 into entry file $1, replacing the existing block if there is one.
write_entry() {
  local entry=$1 block=$2 tmp
  mkdir -p "$(dirname "$entry")"
  if [[ ! -f "$entry" ]]; then
    cp "$block" "$entry"
  elif grep -qxF "$BEGIN_MARKER" "$entry" && grep -qxF "$END_MARKER" "$entry"; then
    tmp=$(mktemp)
    awk -v begin="$BEGIN_MARKER" -v end="$END_MARKER" -v block="$block" '
      $0 == begin { while ((getline l < block) > 0) print l; skipping = 1; next }
      $0 == end && skipping { skipping = 0; next }
      !skipping { print }
    ' "$entry" >"$tmp"
    cat "$tmp" >"$entry"
    rm -f "$tmp"
  else
    warn "${entry#"$project_dir/"} has no generated block; appending one"
    { echo; cat "$block"; } >>"$entry"
  fi
}

for a in "${agents[@]}"; do
  entry='' skills_dir=''
  while IFS='=' read -r k v; do
    case "$k" in
      entry) entry=$v ;;
      skills_dir) skills_dir=$v ;;
    esac
  done < <(grep -v '^[[:space:]]*#' "$repo_root/agents/$a/agent.conf")
  [[ -n "$entry" && -n "$skills_dir" ]] || die "agents/$a/agent.conf needs entry and skills_dir"

  block=$(mktemp)
  render_block "$a" >"$block"
  write_entry "$project_dir/$entry" "$block"
  rm -f "$block"
  echo "$a: wrote $entry"

  for s in "${skills[@]}"; do
    dest="$project_dir/$skills_dir/$s"
    rm -rf "$dest"
    mkdir -p "$dest"
    cp -R "$repo_root/skills/$s/." "$dest/"
    find "$dest" -name .gitkeep -type f -delete
    echo "$a: copied skill $s to $skills_dir/$s"
  done
done
