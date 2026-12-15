#!/bin/bash
set -eu

fixture_dir=''

main() {
    local repo_root
    repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
    fixture_dir="$(mktemp -d)"
    trap cleanup EXIT

    export GIT_CONFIG_NOSYSTEM=1
    export GIT_CONFIG_GLOBAL='/dev/null'
    export GIT_ALLOW_PROTOCOL='file'
    export GIT_TERMINAL_PROMPT=0
    export GIT_AUTHOR_NAME='Fixture'
    export GIT_AUTHOR_EMAIL='fixture@example.invalid'
    export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
    export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

    # Extract only submodule commands; never run the destructive updater itself.
    awk '$1 == "git" && $2 == "submodule" { print }' \
        "$repo_root/bin/dotfiles-update" > "$fixture_dir/update-submodules.sh"
    [[ -s "$fixture_dir/update-submodules.sh" ]] || fail 'No submodule commands found'

    create_repo 'legacy' 'lush'
    git -C "$fixture_dir/legacy" checkout -qb 'legacy'
    create_repo 'main' 'main'
    create_repo 'master' 'master'
    create_repo 'nested' 'main'
    git -C "$fixture_dir/main" submodule add -q "$fixture_dir/nested" 'nested'
    git -C "$fixture_dir/main" commit -qam 'Pin nested submodule'

    create_repo 'parent' 'master'
    git -C "$fixture_dir/parent" submodule add -q -b 'legacy' "$fixture_dir/legacy" 'legacy'
    git -C "$fixture_dir/parent" submodule add -q "$fixture_dir/main" 'main'
    git -C "$fixture_dir/parent" submodule add -q "$fixture_dir/master" 'master'
    git -C "$fixture_dir/parent" commit -qam 'Pin submodules'
    git clone -q "$fixture_dir/parent" "$fixture_dir/checkout"

    local round
    local name
    for round in 'initial' 'existing'; do
        git -C "$fixture_dir/legacy" symbolic-ref HEAD 'refs/heads/legacy'
        for name in 'legacy' 'main' 'master' 'nested'; do
            git -C "$fixture_dir/$name" commit --allow-empty -qm "$round remote tip"
        done
        git -C "$fixture_dir/legacy" symbolic-ref HEAD 'refs/heads/lush'

        (
            cd "$fixture_dir/checkout"
            export branch='master'
            bash -eu "$fixture_dir/update-submodules.sh"
        )

        assert_tip 'legacy' 'legacy' 'legacy'
        assert_tip 'main' 'main' 'main'
        assert_tip 'master' 'master' 'master'
        assert_tip 'main/nested' 'nested' 'main'
        printf 'PASS: %s submodules follow legacy, default main/master and nested main tips\n' "$round"
    done
}

create_repo() {
    local name="$1"
    local default_branch="$2"
    git init -q "$fixture_dir/$name"
    git -C "$fixture_dir/$name" symbolic-ref HEAD "refs/heads/$default_branch"
    git -C "$fixture_dir/$name" commit --allow-empty -qm 'Initial pinned commit'
}

assert_tip() {
    local path="$1"
    local remote="$2"
    local expected_branch="$3"
    local actual
    local expected
    local parent='checkout'
    local module="$path"
    actual="$(git -C "$fixture_dir/checkout/$path" rev-parse HEAD)"
    expected="$(git -C "$fixture_dir/$remote" rev-parse "$expected_branch")"
    [[ "$actual" == "$expected" ]] || fail "$path did not reach $expected_branch tip"

    if [[ "$path" == 'main/nested' ]]; then
        parent='main'
        module='nested'
    fi
    local pinned
    pinned="$(git -C "$fixture_dir/$parent" rev-parse "HEAD:$module")"
    [[ "$actual" != "$pinned" ]] || fail "$path stayed at its pinned commit"
    if git -C "$fixture_dir/checkout/$path" symbolic-ref -q HEAD; then
        fail "$path should use detached HEAD checkout"
    fi
}

cleanup() {
    if [[ -n "$fixture_dir" && -d "$fixture_dir" ]]; then
        rm -rf -- "$fixture_dir"
    fi
}

fail() {
    echo "FAILED: $*" >&2
    exit 1
}

main "$@"
