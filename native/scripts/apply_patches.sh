#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKSPACE_DIR="$(cd "${PROJECT_DIR}/../.." && pwd)"
TIC80_SRC_DIR="${TIC80_SRC_DIR:-${WORKSPACE_DIR}/_tic80_src}"

if git -C "${TIC80_SRC_DIR}" apply --check "${PROJECT_DIR}/patches/0001-tic80-ios-root.patch" 2>/dev/null; then
    git -C "${TIC80_SRC_DIR}" apply "${PROJECT_DIR}/patches/0001-tic80-ios-root.patch"
else
    echo "Root patch is already applied or does not match this Tios80 checkout."
fi

if [[ -e "${TIC80_SRC_DIR}/vendor/lua/.git" ]]; then
    if git -C "${TIC80_SRC_DIR}/vendor/lua" apply --check "${PROJECT_DIR}/patches/0002-lua-ios-disable-system.patch" 2>/dev/null; then
        git -C "${TIC80_SRC_DIR}/vendor/lua" apply "${PROJECT_DIR}/patches/0002-lua-ios-disable-system.patch"
    else
        echo "Lua patch is already applied or does not match this Lua checkout."
    fi
else
    echo "Lua submodule is missing. Run: git -C ${TIC80_SRC_DIR} submodule update --init --recursive"
    exit 0
fi
