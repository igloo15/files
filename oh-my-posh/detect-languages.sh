#!/usr/bin/env bash

root=""
files=""
version=""

# Clear previous values
export POSH_PYTHON_VERSION=""
export POSH_GO_VERSION=""
export POSH_TYPESCRIPT_VERSION=""
export POSH_RUST_VERSION=""
export POSH_DOTNET_VERSION=""

# Only run inside a Git repository
root=$(git rev-parse --show-toplevel 2>/dev/null) || return

files=$(git -C "$root" ls-files --cached --others --exclude-standard)

# Python
if grep -Eq '\.py$|\.ipynb$|(^|/)pyproject\.toml$' <<< "$files"; then
    # Python
    if command -v python3 >/dev/null 2>&1; then
        python_version=$(python3 --version 2>/dev/null | awk '{print $2}')
    elif command -v python >/dev/null 2>&1; then
        python_version=$(python --version 2>/dev/null | awk '{print $2}')
    fi
    export POSH_PYTHON_VERSION="$python_version"
fi

# Go
if grep -Eq '\.go$|(^|/)go\.(mod|work)$' <<< "$files"; then
    if command -v go >/dev/null 2>&1; then
        version=$(go version | awk '{sub(/^go/, "", $3); print $3}')
        export POSH_GO_VERSION="$version"
    fi
fi

# TypeScript
if grep -Eq '\.(ts|tsx)$' <<< "$files"; then
    if command -v node >/dev/null 2>&1; then
        if [[ -x "$root/node_modules/.bin/tsc" ]]; then
            typescript_version=$("$root/node_modules/.bin/tsc" --version 2>/dev/null | awk '{print $2}')
        elif command -v tsc >/dev/null 2>&1; then
            typescript_version=$(tsc --version 2>/dev/null | awk '{print $2}')
        fi
    fi
    export POSH_TYPESCRIPT_VERSION="$typescript_version"
fi

# Rust
if grep -Eq '\.rs$|(^|/)Cargo\.toml$' <<< "$files"; then
    if command -v rustc >/dev/null 2>&1; then
        version=$(rustc --version | awk '{print $2}')
        export POSH_RUST_VERSION="$version"
    fi
fi

# .NET
if grep -Eq '\.(cs|fs|vb)$|\.(csproj|fsproj|vbproj)$|\.slnx?$' <<< "$files"; then
    if command -v dotnet >/dev/null 2>&1; then
        version=$(dotnet --version 2>/dev/null)
        export POSH_DOTNET_VERSION="$version"
    fi
fi