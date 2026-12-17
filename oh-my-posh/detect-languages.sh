#!/usr/bin/env bash

# Re-run detection at most once per cache interval while staying in the same repo.
# Increase/decrease as needed.
: "${POSH_DETECT_CACHE_TTL:=60}"

# Find Git repository root.
_posh_root=$(git rev-parse --show-toplevel 2>/dev/null) || {
    export POSH_PYTHON_VERSION=""
    export POSH_GO_VERSION=""
    export POSH_TYPESCRIPT_VERSION=""
    export POSH_RUST_VERSION=""
    export POSH_DOTNET_VERSION=""
    return 0 2>/dev/null || exit 0
}

_posh_root=${_posh_root%$'\n'}
_posh_now=$(date +%s)

# Use cached values when still inside the same repository and cache is fresh.
if [[ "$_posh_root" == "${_POSH_CACHE_ROOT:-}" ]] &&
   (( _posh_now - ${_POSH_CACHE_TIME:-0} < POSH_DETECT_CACHE_TTL )); then
    export POSH_PYTHON_VERSION="${_POSH_CACHE_PYTHON:-}"
    export POSH_GO_VERSION="${_POSH_CACHE_GO:-}"
    export POSH_TYPESCRIPT_VERSION="${_POSH_CACHE_TYPESCRIPT:-}"
    export POSH_RUST_VERSION="${_POSH_CACHE_RUST:-}"
    export POSH_DOTNET_VERSION="${_POSH_CACHE_DOTNET:-}"
    return 0 2>/dev/null || exit 0
fi

# Clear values before detecting this repository.
_posh_python=""
_posh_go=""
_posh_typescript=""
_posh_rust=""
_posh_dotnet=""

# Run Git file enumeration only once per detection.
_posh_files=$(git -C "$_posh_root" ls-files --cached --others --exclude-standard)

# Python
if grep -Eq '\.py$|\.ipynb$|(^|/)pyproject\.toml$' <<< "$_posh_files"; then
    if command -v python3 >/dev/null 2>&1; then
        _posh_python=$(python3 --version 2>/dev/null | awk '{print $2}')
    elif command -v python >/dev/null 2>&1; then
        _posh_python=$(python --version 2>/dev/null | awk '{print $2}')
    fi
fi

# Go
if grep -Eq '\.go$|(^|/)go\.(mod|work)$' <<< "$_posh_files"; then
    if command -v go >/dev/null 2>&1; then
        _posh_go=$(go version 2>/dev/null | awk '{sub(/^go/, "", $3); print $3}')
    fi
fi

# TypeScript
if grep -Eq '\.(ts|tsx)$' <<< "$_posh_files"; then
    if command -v node >/dev/null 2>&1; then
        if [[ -x "$_posh_root/node_modules/.bin/tsc" ]]; then
            _posh_typescript=$(
                "$_posh_root/node_modules/.bin/tsc" --version 2>/dev/null |
                    awk '{print $2}'
            )
        elif command -v tsc >/dev/null 2>&1; then
            _posh_typescript=$(tsc --version 2>/dev/null | awk '{print $2}')
        fi
    fi
fi

# Rust
if grep -Eq '\.rs$|(^|/)Cargo\.toml$' <<< "$_posh_files"; then
    if command -v rustc >/dev/null 2>&1; then
        _posh_rust=$(rustc --version 2>/dev/null | awk '{print $2}')
    fi
fi

# .NET
if grep -Eq '\.(cs|fs|vb)$|\.(csproj|fsproj|vbproj)$|\.slnx?$' <<< "$_posh_files"; then
    if command -v dotnet >/dev/null 2>&1; then
        _posh_dotnet=$(dotnet --version 2>/dev/null)
    fi
fi

# Save cache.
_POSH_CACHE_ROOT="$_posh_root"
_POSH_CACHE_TIME="$_posh_now"
_POSH_CACHE_PYTHON="$_posh_python"
_POSH_CACHE_GO="$_posh_go"
_POSH_CACHE_TYPESCRIPT="$_posh_typescript"
_POSH_CACHE_RUST="$_posh_rust"
_POSH_CACHE_DOTNET="$_posh_dotnet"

# Export values used by the oh-my-posh theme.
export POSH_PYTHON_VERSION="$_posh_python"
export POSH_GO_VERSION="$_posh_go"
export POSH_TYPESCRIPT_VERSION="$_posh_typescript"
export POSH_RUST_VERSION="$_posh_rust"
export POSH_DOTNET_VERSION="$_posh_dotnet"
