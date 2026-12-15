# Clear previous values on every prompt.
$env:POSH_PYTHON_VERSION = ''
$env:POSH_GO_VERSION = ''
$env:POSH_TYPESCRIPT_VERSION = ''
$env:POSH_RUST_VERSION = ''
$env:POSH_DOTNET_VERSION = ''

# Find the Git repository root.
$root = & git rev-parse --show-toplevel 2>$null

if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($root)) {
    return
}

$root = $root.Trim()

# Include tracked and untracked, non-ignored files.
$files = @(
    & git -C $root ls-files --cached --others --exclude-standard
)

# Python
if ($files -match '\.py$|\.ipynb$|(^|/)pyproject\.toml$') {
    if ($null -ne (Get-Command python3 -ErrorAction SilentlyContinue)) {
        $env:POSH_PYTHON_VERSION = (
            & python3 --version 2>&1
        ) -replace '^Python\s+', ''
    }
    elseif ($null -ne (Get-Command python -ErrorAction SilentlyContinue)) {
        $env:POSH_PYTHON_VERSION = (
            & python --version 2>&1
        ) -replace '^Python\s+', ''
    }
}

# Go
if ($files -match '\.go$|(^|/)go\.(mod|work)$') {
    if ($null -ne (Get-Command go -ErrorAction SilentlyContinue)) {
        $goVersion = & go version 2>$null

        if ($goVersion -match '\bgo([0-9][^\s]*)') {
            $env:POSH_GO_VERSION = $Matches[1]
        }
    }
}

# TypeScript
if ($files -match '\.(ts|tsx)$') {
    if ($null -ne (Get-Command node -ErrorAction SilentlyContinue)) {
        $localTsc = Join-Path $root 'node_modules/.bin/tsc'

        if (Test-Path -LiteralPath $localTsc -PathType Leaf) {
            $typescriptVersion = & $localTsc --version 2>$null
        }
        elseif ($null -ne (Get-Command tsc -ErrorAction SilentlyContinue)) {
            $typescriptVersion = & tsc --version 2>$null
        }

        if ($typescriptVersion -match '\b([0-9]+\.[0-9]+\.[0-9]+)\b') {
            $env:POSH_TYPESCRIPT_VERSION = $Matches[1]
        }
    }
}

# Rust
if ($files -match '\.rs$|(^|/)Cargo\.toml$') {
    if ($null -ne (Get-Command rustc -ErrorAction SilentlyContinue)) {
        $rustVersion = & rustc --version 2>$null

        if ($rustVersion -match '\brustc\s+([0-9][^\s]*)') {
            $env:POSH_RUST_VERSION = $Matches[1]
        }
    }
}

# .NET
if ($files -match '\.(cs|fs|vb)$|\.(csproj|fsproj|vbproj)$|\.slnx?$') {
    if ($null -ne (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        $env:POSH_DOTNET_VERSION = (& dotnet --version 2>$null).Trim()
    }
}
