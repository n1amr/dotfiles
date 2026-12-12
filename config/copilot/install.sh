#!/bin/bash
set -eu

main() {
    local config_dir copilot_dir skills_dir skill_name='writing-clearly-and-concisely'

    [[ "$(uname -s)" == 'Linux' ]] || return 0
    config_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
    copilot_dir="${1:-$HOME}/.copilot"
    skills_dir="$copilot_dir/skills"

    ensure_local_directory "$copilot_dir" || return 0
    if [[ ! -f "$config_dir/copilot-instructions.md" ||
          ! -f "$config_dir/skills/$skill_name/SKILL.md" ]]; then
        printf 'Copilot: missing instructions or skill in %s.\n' "$config_dir" >&2
        return 1
    fi
    mkdir -p -- "$copilot_dir"
    link_config "$config_dir/copilot-instructions.md" "$copilot_dir/copilot-instructions.md"

    ensure_local_directory "$skills_dir" || return 0
    mkdir -p -- "$skills_dir"
    link_config "$config_dir/skills/$skill_name" "$skills_dir/$skill_name"
}

ensure_local_directory() {
    local path="$1"

    if [[ -L "$path" || ( -e "$path" && ! -d "$path" ) ]]; then
        printf 'Copilot: leaving existing %s untouched.\n' "$path" >&2
        return 1
    fi
}

link_config() {
    local source="$1" destination="$2"

    if [[ -L "$destination" && "$destination" -ef "$source" ]]; then
        return 0
    fi
    if [[ -e "$destination" || -L "$destination" ]]; then
        printf 'Copilot: leaving existing %s untouched.\n' "$destination" >&2
        return 0
    fi
    ln -sT -- "$source" "$destination"
}

main "$@"
