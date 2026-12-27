#!/usr/bin/env bash
# Sourced by the maintainer tools. A checkout can have multiple remotes and
# gh can independently remember a default repository. Pin both destinations.
export GH_HOST=github.com
export GH_REPO=AnthonyFloyd/subwave-desktop
readonly GH_HOST GH_REPO

fork_remote() {
    local remote url
    while IFS= read -r remote; do
        url="$(git remote get-url "$remote")" || continue
        case "${url%.git}" in
            "https://github.com/$GH_REPO"|"git@github.com:$GH_REPO"|"ssh://git@github.com/$GH_REPO")
                printf '%s\n' "$remote"
                return 0 ;;
        esac
    done < <(git remote)
    echo "error: no Git remote for https://github.com/$GH_REPO" >&2
    return 1
}
