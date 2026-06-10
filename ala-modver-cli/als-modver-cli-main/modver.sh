#!/usr/bin/env bash

source "$(dirname "${BASH_SOURCE[0]}")/../../version"

VERSION_REVISION=$(git rev-list HEAD --count)

VERSION_FULL_DOTTED_3="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_REVISION}"
VERSION_FULL_DOTTED_4="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_REVISION}.${VERSION_BUILD}"

VERSION_FULL_DOTTED="$VERSION_FULL_DOTTED_4"

show_version() {
    local style="full"

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -s|--style)
                style="$2"
                shift 2
                ;;
            *)
                shift
                ;;
        esac
    done

    case "$style" in
        full)             echo "$VERSION_FULL_DOTTED_4" ;;
        semver|revision)  echo "$VERSION_FULL_DOTTED_3" ;;
        *)                echo "modver: invalid style '$style'. Valid values: full, semver, revision" >&2 ; exit 1 ;;
    esac
}

if [[ $# -gt 0 ]] && [[ "$1" == "show" ]]; then
    shift
    show_version "$@"
else
    echo "usage: modver show [-s|--style full|semver|revision]"
    exit 1
fi
