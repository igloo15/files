# Oh My Posh Setup: FiraCode Nerd Font, Custom Theme, and Language Detection

This guide sets up [Oh My Posh](https://ohmyposh.dev/) with:

- the **FiraCode Nerd Font**
- the custom theme at [`custom.omp.jsonc`](https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc)
- optional language-version detection for Python, Go, TypeScript, Rust, and
  .NET.

The custom theme already contains text segments for the language environment
variables populated by the scripts below. The theme also uses Nerd Font glyphs,
so installing FiraCode Nerd Font is required for the icons to render correctly.

Supported languages:

- Python
- Go
- TypeScript
- Rust
- .NET

The scripts detect source files from both the Git index and untracked,
non-ignored files. Detection only runs inside a Git repository.

## Environment variables

| Language | Environment variable |
| --- | --- |
| Python | `POSH_PYTHON_VERSION` |
| Go | `POSH_GO_VERSION` |
| TypeScript | `POSH_TYPESCRIPT_VERSION` |
| Rust | `POSH_RUST_VERSION` |
| .NET | `POSH_DOTNET_VERSION` |

Values are cleared before each detection run, so a value from a previous
directory is not retained.

## Requirements

- [Oh My Posh](https://ohmyposh.dev/)
- Git
- FiraCode Nerd Font
- The language tools you want to detect, such as `python3`, `go`, `node`,
  `rustc`, or `dotnet`

The scripts do not require every language tool to be installed. Missing tools
are simply skipped.

## Install Oh My Posh

Follow the official [Oh My Posh installation guide](https://ohmyposh.dev/docs/installation/linux)
for your platform. Confirm that it is available on `PATH`:

```text
oh-my-posh version
```

On Linux, also confirm that Git is installed:

```bash
git --version
```

On Windows:

```powershell
git --version
```

## Install FiraCode Nerd Font

Oh My Posh can install Nerd Fonts for the current user on both Linux and
Windows. This is simpler than downloading and registering font files manually:

```text
oh-my-posh font install FiraCode
```

If the name changes or is not recognized, search the available font names:

### Linux

```bash
oh-my-posh font list | grep -i fira
```

### Windows PowerShell

```powershell
oh-my-posh font list | Select-String -Pattern 'fira'
```

Then pass the exact name returned by the list command to `font install`.
Installing as a regular user installs the font in the user font directory;
running as root or Administrator installs it system-wide.

After installation, configure your terminal emulator to use the installed
family, normally **FiraCode Nerd Font** or **FiraCode Nerd Font Mono**. Font
installation alone does not change the terminal's selected font. Restart the
terminal if the new family is not immediately available.

For WSL or a remote Linux shell, configure the font in the host terminal that
displays the shell. Installing a font inside WSL does not install it in the
Windows host.

## Use the custom theme

The custom theme is maintained at this raw GitHub URL:

```text
https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc
```

The shell initialization examples below reference this URL directly, so no
local theme download is required. The theme is fetched when Oh My Posh starts;
using a local copy is an optional alternative if offline startup or pinned
versions are important.

## Linux

### 1. Install the Bash script

Download the Bash script directly from GitHub:

```bash
mkdir -p ~/.config/ohmyposh
curl -fsSL \
  'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/detect-languages.sh' \
  -o ~/.config/ohmyposh/detect-languages.sh
chmod 700 ~/.config/ohmyposh/detect-languages.sh
```

This saves the script as:

```text
~/.config/ohmyposh/detect-languages.sh
```

Example directory creation and permission setup:

```bash
mkdir -p ~/.config/ohmyposh
```

The script is sourced rather than executed as a separate process. This is
required because the exported variables must remain in the current shell.
After saving the script, optionally restrict access to the directory and file:

```bash
chmod 700 ~/.config/ohmyposh
chmod 700 ~/.config/ohmyposh/detect-languages.sh
```

### 2. Configure Bash

Add this to `~/.bashrc`:

```bash
eval "$(oh-my-posh init bash --config 'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc')"

set_poshcontext() {
    . "$HOME/.config/ohmyposh/detect-languages.sh"
}
```

The `set_poshcontext` override must come after the Oh My Posh initialization,
because Oh My Posh defines its default hook during initialization.

Reload Bash:

```bash
source ~/.bashrc
```

### 3. Configure Zsh

For Zsh, save the equivalent script as:

```text
~/.config/ohmyposh/detect-languages.zsh
```

The script only uses Bash-compatible syntax that is also supported by Zsh.
Add this to `~/.zshrc`:

```zsh
eval "$(oh-my-posh init zsh --config 'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc')"

set_poshcontext() {
    . "$HOME/.config/ohmyposh/detect-languages.zsh"
}
```

Reload Zsh:

```zsh
source ~/.zshrc
```

### Linux script

```bash
#!/usr/bin/env bash

root=""
files=""
version=""
python_version=""
typescript_version=""

export POSH_PYTHON_VERSION=""
export POSH_GO_VERSION=""
export POSH_TYPESCRIPT_VERSION=""
export POSH_RUST_VERSION=""
export POSH_DOTNET_VERSION=""

root=$(git rev-parse --show-toplevel 2>/dev/null) || return
files=$(git -C "$root" ls-files --cached --others --exclude-standard)

if grep -Eq '\.py$|\.ipynb$|(^|/)pyproject\.toml$' <<< "$files"; then
    if command -v python3 >/dev/null 2>&1; then
        python_version=$(python3 --version 2>/dev/null | awk '{print $2}')
    elif command -v python >/dev/null 2>&1; then
        python_version=$(python --version 2>/dev/null | awk '{print $2}')
    fi
    export POSH_PYTHON_VERSION="$python_version"
fi

if grep -Eq '\.go$|(^|/)go\.(mod|work)$' <<< "$files"; then
    if command -v go >/dev/null 2>&1; then
        version=$(go version | awk '{sub(/^go/, "", $3); print $3}')
        export POSH_GO_VERSION="$version"
    fi
fi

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

if grep -Eq '\.rs$|(^|/)Cargo\.toml$' <<< "$files"; then
    if command -v rustc >/dev/null 2>&1; then
        version=$(rustc --version | awk '{print $2}')
        export POSH_RUST_VERSION="$version"
    fi
fi

if grep -Eq '\.(cs|fs|vb)$|\.(csproj|fsproj|vbproj)$|\.slnx?$' <<< "$files"; then
    if command -v dotnet >/dev/null 2>&1; then
        version=$(dotnet --version 2>/dev/null)
        export POSH_DOTNET_VERSION="$version"
    fi
fi
```

## Windows PowerShell

This setup works in PowerShell 7 (`pwsh`) and Windows PowerShell where the
required commands are available on `PATH`.

### 1. Install the PowerShell script

Download the PowerShell script directly from GitHub:

```powershell
$scriptDirectory = Join-Path $HOME '.config\ohmyposh'
New-Item -ItemType Directory -Path $scriptDirectory -Force | Out-Null

Invoke-WebRequest `
  -Uri 'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/detect-languages.ps1' `
  -OutFile (Join-Path $scriptDirectory 'detect-languages.ps1')
```

This saves the script as:

```text
$HOME\.config\ohmyposh\detect-languages.ps1
```

For a conventional Windows location, this is typically:

```text
C:\Users\<username>\.config\ohmyposh\detect-languages.ps1
```

Create the directory if necessary:

```powershell
New-Item -ItemType Directory -Path "$HOME\.config\ohmyposh" -Force
```

### 2. Configure the PowerShell profile

Add this to your PowerShell profile, `$PROFILE`:

```powershell
oh-my-posh init pwsh --config 'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc' |
    Invoke-Expression

function Set-PoshContext {
    param(
        [bool] $OriginalStatus
    )

    . "$HOME\.config\ohmyposh\detect-languages.ps1"
}
```

The leading dot is important. It dot-sources the script in the current
PowerShell scope so its `$env:` assignments remain available to Oh My Posh.

Reload the profile:

```powershell
. $PROFILE
```

If script execution is blocked, inspect the current policy:

```powershell
Get-ExecutionPolicy -List
```

Use an execution-policy setting appropriate for your environment. Do not
blindly weaken system-wide policy; a per-user setting is usually sufficient:

```powershell
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

### PowerShell script

```powershell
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
$files = @(& git -C $root ls-files --cached --others --exclude-standard)

if ($files -match '\.py$|\.ipynb$|(^|/)pyproject\.toml$') {
    if ($null -ne (Get-Command python3 -ErrorAction SilentlyContinue)) {
        $env:POSH_PYTHON_VERSION = ((& python3 --version 2>&1) -replace '^Python\s+', '')
    }
    elseif ($null -ne (Get-Command python -ErrorAction SilentlyContinue)) {
        $env:POSH_PYTHON_VERSION = ((& python --version 2>&1) -replace '^Python\s+', '')
    }
}

if ($files -match '\.go$|(^|/)go\.(mod|work)$') {
    if ($null -ne (Get-Command go -ErrorAction SilentlyContinue)) {
        $goVersion = & go version 2>$null
        if ($goVersion -match '\bgo([0-9][^\s]*)') {
            $env:POSH_GO_VERSION = $Matches[1]
        }
    }
}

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

if ($files -match '\.rs$|(^|/)Cargo\.toml$') {
    if ($null -ne (Get-Command rustc -ErrorAction SilentlyContinue)) {
        $rustVersion = & rustc --version 2>$null
        if ($rustVersion -match '\brustc\s+([0-9][^\s]*)') {
            $env:POSH_RUST_VERSION = $Matches[1]
        }
    }
}

if ($files -match '\.(cs|fs|vb)$|\.(csproj|fsproj|vbproj)$|\.slnx?$') {
    if ($null -ne (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        $env:POSH_DOTNET_VERSION = (& dotnet --version 2>$null).Trim()
    }
}
```

## How the custom theme uses the detected versions

The custom theme at the raw URL already contains these segments:

- Python: `POSH_PYTHON_VERSION`
- Go: `POSH_GO_VERSION`
- TypeScript: `POSH_TYPESCRIPT_VERSION`
- Rust: `POSH_RUST_VERSION`
- .NET: `POSH_DOTNET_VERSION`

No theme edit is required after installing the custom theme. The following is
the relevant pattern used by those segments:

```text
{{ if .Env.POSH_PYTHON_VERSION }} ... {{ .Env.POSH_PYTHON_VERSION }} ... {{ end }}
```

The segment is empty when the corresponding environment variable is empty.

## Add values to another Oh My Posh theme

Add a `text` segment to the relevant prompt block in your JSON, YAML, or TOML
theme. For JSON:

```json
{
  "type": "text",
  "style": "plain",
  "template": "{{ if .Env.POSH_PYTHON_VERSION }} Python {{ .Env.POSH_PYTHON_VERSION }}{{ end }}{{ if .Env.POSH_GO_VERSION }} Go {{ .Env.POSH_GO_VERSION }}{{ end }}{{ if .Env.POSH_TYPESCRIPT_VERSION }} TypeScript {{ .Env.POSH_TYPESCRIPT_VERSION }}{{ end }}{{ if .Env.POSH_RUST_VERSION }} Rust {{ .Env.POSH_RUST_VERSION }}{{ end }}{{ if .Env.POSH_DOTNET_VERSION }} .NET {{ .Env.POSH_DOTNET_VERSION }}{{ end }}"
}
```

The segment stays empty when no supported project files are present. This
section is only needed if you replace the custom theme with another theme.

## Verify the setup

Open a terminal in a Git repository containing one of the supported file types.
Run the relevant checks:

In Bash or Zsh, use:

```bash
printf '%s\n' "$POSH_PYTHON_VERSION" "$POSH_GO_VERSION" "$POSH_TYPESCRIPT_VERSION" "$POSH_RUST_VERSION" "$POSH_DOTNET_VERSION"
```

In PowerShell, use:

```powershell
$env:POSH_PYTHON_VERSION
$env:POSH_GO_VERSION
$env:POSH_TYPESCRIPT_VERSION
$env:POSH_RUST_VERSION
$env:POSH_DOTNET_VERSION
```

Preview the configured theme directly:

```bash
oh-my-posh print primary --config 'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc'
```

On PowerShell:

```powershell
oh-my-posh print primary --config 'https://raw.githubusercontent.com/igloo15/files/refs/heads/main/oh-my-posh/custom.omp.jsonc'
```

Change to a directory outside a Git repository and confirm the values are
empty.

## Performance notes

`set_poshcontext` runs before each prompt. Each run performs a Git file scan and
may invoke language version commands. This is simple and always current, but it
can be noticeable in very large repositories.

If prompt rendering becomes slow, the next improvement should be caching the
repository root, file list, and tool versions for a short duration. Do not add
Oh My Posh segment caching for these environment-variable values unless the
cache lifetime is intentional; otherwise the displayed values can become
stale.

## Common problems

### Values never appear

Confirm that the hook override comes **after** the Oh My Posh initialization.
Then reload the shell profile.

### Values disappear after the script finishes

The script was probably executed in a child process. Source it instead:

```bash
. "$HOME/.config/ohmyposh/detect-languages.sh"
```

or dot-source it in PowerShell:

```powershell
. "$HOME\.config\ohmyposh\detect-languages.ps1"
```

### TypeScript is not detected

The script checks for `node` before using TypeScript. Ensure Node.js is on
`PATH`. It prefers the repository-local compiler at
`node_modules/.bin/tsc`, then falls back to the global `tsc` command.

### The prompt is slow

Run the commands in the scripts manually and identify the slow command. Git
scanning and commands that initialize large toolchains are the usual causes.
