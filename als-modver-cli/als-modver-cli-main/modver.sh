#!/usr/bin/env bash
# Copyright © 2026 Brendon Matheson
# SPDX-License-Identifier: MIT

find_version_file() {
    local dir="$PWD"
    while true; do
        if [[ -f "$dir/version" ]]; then
            echo "$dir/version"
            return 0
        fi
        if [[ -d "$dir/.git" ]] || [[ -f "$dir/.git" ]]; then
            break
        fi
        local parent
        parent="$(dirname "$dir")"
        if [[ "$parent" == "$dir" ]]; then
            break
        fi
        dir="$parent"
    done
    return 1
}

version_file=$(find_version_file) || {
    echo "modver: version file not found" >&2
    exit 1
}
source "$version_file"

VERSION_REVISION=$(git rev-list HEAD --count)

VERSION_FULL_DOTTED_3="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_REVISION}"
VERSION_FULL_DOTTED_4="${VERSION_MAJOR}.${VERSION_MINOR}.${VERSION_REVISION}.${VERSION_BUILD}"

VERSION_FULL_DOTTED="$VERSION_FULL_DOTTED_4"

resolve_version() {
    local style="$1"
    case "$style" in
        full)             echo "$VERSION_FULL_DOTTED_4" ;;
        semver|revision)  echo "$VERSION_FULL_DOTTED_3" ;;
        *)                echo "modver: invalid style '$style'. Valid values: full, semver, revision" >&2 ; exit 1 ;;
    esac
}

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

    resolve_version "$style"
}

patch_packagejson() {
    local style="semver"
    local file="package.json"

    while [[ $# -gt 0 ]]; do
        case "$1" in
            -s|--style)
                style="$2"
                shift 2
                ;;
            -f|--file)
                file="$2"
                shift 2
                ;;
            *)
                shift
                ;;
        esac
    done

    local version
    version=$(resolve_version "$style")

    if [[ ! -f "$file" ]]; then
        echo "modver: file not found: $file" >&2
        exit 1
    fi

    node -e "const fs=require('fs');const f=process.argv[1];const p=JSON.parse(fs.readFileSync(f,'utf8'));p.version='$version';fs.writeFileSync(f,JSON.stringify(p,null,2)+'\n')" "$file"
}

if [[ $# -gt 0 ]]; then
    case "$1" in
        show)
            shift
            show_version "$@"
            ;;
        packagejson)
            shift
            patch_packagejson "$@"
            ;;
        *)
            echo "usage: modver show [-s|--style full|semver|revision]"
            echo "       modver packagejson [-s|--style full|semver|revision] [-f|--file path]"
            exit 1
            ;;
    esac
else
    echo "usage: modver show [-s|--style full|semver|revision]"
    echo "       modver packagejson [-s|--style full|semver|revision] [-f|--file path]"
    exit 1
fi
