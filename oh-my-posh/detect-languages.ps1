# Refresh expensive detection at most once per repository per TTL.
$ttl = 120

if ($env:POSH_DETECT_CACHE_TTL -match '^\d+$') {
    $ttl = [int]$env:POSH_DETECT_CACHE_TTL
}

$now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()

# Clear displayed values before detection.
$env:POSH_PYTHON_VERSION = ''
$env:POSH_GO_VERSION = ''
$env:POSH_TYPESCRIPT_VERSION = ''
$env:POSH_RUST_VERSION = ''
$env:POSH_DOTNET_VERSION = ''

# Find Git repository root.
$root = & git rev-parse --show-toplevel 2>$null

if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($root)) {
    $global:POSH_DETECT_CACHE_ROOT = ''
    return
}

$root = $root.Trim()

# Reuse cached values when still inside the same repository.
$cacheIsValid = (
    $global:POSH_DETECT_CACHE_ROOT -eq $root -and
    $global:POSH_DETECT_CACHE_TIME -and
    ($now - [long]$global:POSH_DETECT_CACHE_TIME) -lt $ttl
)

if ($cacheIsValid) {
    $env:POSH_PYTHON_VERSION = $global:POSH_DETECT_CACHE_PYTHON
    $env:POSH_GO_VERSION = $global:POSH_DETECT_CACHE_GO
    $env:POSH_TYPESCRIPT_VERSION = $global:POSH_DETECT_CACHE_TYPESCRIPT
    $env:POSH_RUST_VERSION = $global:POSH_DETECT_CACHE_RUST
    $env:POSH_DOTNET_VERSION = $global:POSH_DETECT_CACHE_DOTNET
    return
}

# Enumerate repository files once per detection.
$files = @(
    & git -C $root ls-files --cached --others --exclude-standard
)

$pythonVersion = ''
$goVersion = ''
$typescriptVersion = ''
$rustVersion = ''
$dotnetVersion = ''

# Python
if ($files -match '\.py$|\.ipynb$|(^|/)pyproject\.toml$') {
    foreach ($pythonCommand in @('python3', 'python', 'py')) {
        if ($null -eq (Get-Command $pythonCommand -ErrorAction SilentlyContinue)) {
            continue
        }

        $pythonOutput = (
            & $pythonCommand --version 2>&1 |
                Out-String
        ).Trim()

        if ($pythonOutput -match '\bPython\s+([0-9]+\.[0-9]+\.[0-9]+)\b') {
            $pythonVersion = $Matches[1]
            break
        }
    }
}

# Go
if ($files -match '\.go$|(^|/)go\.(mod|work)$') {
    if ($null -ne (Get-Command go -ErrorAction SilentlyContinue)) {
        $output = & go version 2>$null

        if ($output -match '\bgo([0-9][^\s]*)') {
            $goVersion = $Matches[1]
        }
    }
}

# TypeScript
if ($files -match '\.(ts|tsx)$') {
    if ($null -ne (Get-Command node -ErrorAction SilentlyContinue)) {
        $localTsc = Join-Path $root 'node_modules/.bin/tsc'

        if (Test-Path -LiteralPath $localTsc -PathType Leaf) {
            $output = & $localTsc --version 2>$null
        }
        elseif ($null -ne (Get-Command tsc -ErrorAction SilentlyContinue)) {
            $output = & tsc --version 2>$null
        }

        if ($output -match '\b([0-9]+\.[0-9]+\.[0-9]+)\b') {
            $typescriptVersion = $Matches[1]
        }
    }
}

# Rust
if ($files -match '\.rs$|(^|/)Cargo\.toml$') {
    if ($null -ne (Get-Command rustc -ErrorAction SilentlyContinue)) {
        $output = & rustc --version 2>$null

        if ($output -match '\brustc\s+([0-9][^\s]*)') {
            $rustVersion = $Matches[1]
        }
    }
}

# .NET
if ($files -match '\.(cs|fs|vb)$|\.(csproj|fsproj|vbproj)$|\.slnx?$') {
    if ($null -ne (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        $dotnetVersion = (& dotnet --version 2>$null).Trim()
    }
}

# Save process-wide cache.
$global:POSH_DETECT_CACHE_ROOT = $root
$global:POSH_DETECT_CACHE_TIME = $now
$global:POSH_DETECT_CACHE_PYTHON = $pythonVersion
$global:POSH_DETECT_CACHE_GO = $goVersion
$global:POSH_DETECT_CACHE_TYPESCRIPT = $typescriptVersion
$global:POSH_DETECT_CACHE_RUST = $rustVersion
$global:POSH_DETECT_CACHE_DOTNET = $dotnetVersion

# Export values used by oh-my-posh.
$env:POSH_PYTHON_VERSION = $pythonVersion
$env:POSH_GO_VERSION = $goVersion
$env:POSH_TYPESCRIPT_VERSION = $typescriptVersion
$env:POSH_RUST_VERSION = $rustVersion
$env:POSH_DOTNET_VERSION = $dotnetVersion
