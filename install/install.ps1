<#
.SYNOPSIS
Installs the shared agent docs of this repository into a project.

.DESCRIPTION
Same behavior as install/install.sh. Reads PROJECT_DIR/.agent-config.yaml
(see templates/agent-config.yaml), then for each agent writes the generated block
into its entry file and copies the selected skills into its skills directory.
Placeholders are not substituted; agents resolve `{key}` through the Project facts table.
Every `{key}` outside fenced code blocks must have a value in `facts`; keys missing inside
fenced code blocks only produce a warning, since code may use braces itself.

.EXAMPLE
pwsh install/install.ps1 ../my-project
#>
param(
  [string]$ProjectDir = '.'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$BeginMarker = '<!-- agent-config:begin -->'
$EndMarker = '<!-- agent-config:end -->'
$NamePattern = '^[a-z0-9][a-z0-9_-]*$'
$Utf8 = New-Object System.Text.UTF8Encoding($false)

$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$ProjectDir = (Resolve-Path $ProjectDir).Path
$Config = Join-Path $ProjectDir '.agent-config.yaml'

function Fail([string]$Message) {
  [Console]::Error.WriteLine("error: $Message")
  exit 1
}

function Read-Lines([string]$Path) {
  return [IO.File]::ReadAllLines($Path, $Utf8)
}

function Remove-Quotes([string]$Value) {
  if ($Value -match '^"(.*)"$' -or $Value -match "^'(.*)'$") { return $Matches[1] }
  return $Value
}

if (-not (Test-Path $Config -PathType Leaf)) {
  Fail "$Config not found (copy templates/agent-config.yaml to start)"
}

# Parses the restricted YAML subset described in templates/agent-config.yaml.
$lists = @{ agents = @(); skills = @(); instructions = @() }
$hasInstructions = $false
$facts = [ordered]@{}
$section = ''
$lineNo = 0
foreach ($line in (Read-Lines $Config)) {
  $lineNo++
  if ($line -match '^\s*(#|$)') { continue }
  if ($line -match '^([A-Za-z_]+):(.*)$') {
    $section = ''
    $key = $Matches[1]
    $value = $Matches[2].Trim()
    if ($key -eq 'facts') {
      if ($value -ne '') { Fail "$Config line ${lineNo}: facts must be a mapping on the following lines" }
      $section = 'facts'
      continue
    }
    if ($lists.ContainsKey($key)) {
      if ($value -notmatch '^\[(.*)\]$') { Fail "$Config line ${lineNo}: $key must be an inline list such as [a, b]" }
      if ($key -eq 'instructions') { $hasInstructions = $true }
      foreach ($item in $Matches[1].Split(',')) {
        $item = Remove-Quotes $item.Trim()
        if ($item -eq '') { continue }
        if ($item -notmatch $NamePattern) { Fail "invalid name in ${key}: $item" }
        $lists[$key] += $item
      }
      continue
    }
    Fail "$Config line ${lineNo}: unknown key: $key"
  }
  if ($section -eq 'facts' -and $line -match '^  ([a-z][a-z0-9_]*):(.*)$') {
    $facts[$Matches[1]] = Remove-Quotes $Matches[2].Trim()
    continue
  }
  Fail "$Config line ${lineNo}: unsupported line: $line"
}

$agents = $lists.agents
$skills = $lists.skills
$instructions = $lists.instructions
if ($agents.Count -eq 0) { Fail 'agents must list at least one agent' }
if (-not $hasInstructions) {
  $instructions = @(Get-ChildItem (Join-Path $RepoRoot 'instructions') -Filter '*.md' |
    Sort-Object Name | ForEach-Object { $_.BaseName })
}

foreach ($a in $agents) {
  if (-not (Test-Path (Join-Path $RepoRoot "agents/$a/agent.conf"))) { Fail "unknown agent: $a" }
}
foreach ($s in $skills) {
  if (-not (Test-Path (Join-Path $RepoRoot "skills/$s/SKILL.md"))) { Fail "unknown skill: $s" }
}
foreach ($i in $instructions) {
  if (-not (Test-Path (Join-Path $RepoRoot "instructions/$i.md"))) { Fail "unknown instruction: $i" }
}

$fenceRegex = '^\s*(```|~~~)'

# Checks that every `{key}` in the sources has a value in facts.
$sources = @()
foreach ($a in $agents) {
  $header = Join-Path $RepoRoot "agents/$a/header.md"
  if (Test-Path $header) { $sources += $header }
}
foreach ($i in $instructions) { $sources += (Join-Path $RepoRoot "instructions/$i.md") }
foreach ($s in $skills) {
  $sources += @(Get-ChildItem (Join-Path $RepoRoot "skills/$s") -Recurse -File -Filter '*.md' |
    Sort-Object FullName | ForEach-Object { $_.FullName })
}

$missing = $false
foreach ($file in $sources) {
  $relative = $file.Substring($RepoRoot.Length + 1).Replace('\', '/')
  $fenced = $false
  $n = 0
  foreach ($line in (Read-Lines $file)) {
    $n++
    if ($line -match $fenceRegex) { $fenced = -not $fenced; continue }
    foreach ($m in [regex]::Matches($line, '\{([a-z][a-z0-9_]*)\}')) {
      $key = $m.Groups[1].Value
      if ($facts.Contains($key)) { continue }
      if ($fenced) {
        [Console]::Error.WriteLine("warning: ${relative}:${n}: no value for {$key} in facts (inside a code block)")
      } else {
        [Console]::Error.WriteLine("error: ${relative}:${n}: no value for {$key} in facts")
        $missing = $true
      }
    }
  }
}
if ($missing) { exit 1 }

# Returns the lines of a markdown file with every heading outside fenced code blocks demoted by one level.
function Get-DemotedLines([string]$Path) {
  $fenced = $false
  foreach ($line in (Read-Lines $Path)) {
    if ($line -match $fenceRegex) { $fenced = -not $fenced }
    if (-not $fenced -and $line -match '^#+ ') { "#$line" } else { $line }
  }
}

# Returns the lines of the generated block for an agent.
function Get-BlockLines([string]$Agent) {
  $BeginMarker
  '<!-- このブロックは docs_skills の install が生成する。値は .agent-config.yaml を直し、install をやり直す -->'
  ''
  $header = Join-Path $RepoRoot "agents/$Agent/header.md"
  if (Test-Path $header) { Read-Lines $header; '' }
  foreach ($i in $instructions) {
    Get-DemotedLines (Join-Path $RepoRoot "instructions/$i.md")
    ''
  }
  '## Project facts'
  ''
  '本文と skills の中の `{key}` は、次の表の値に読み替える。'
  ''
  '| key | 値 |'
  '| --- | --- |'
  foreach ($key in $facts.Keys) {
    '| `{0}` | {1} |' -f $key, ($facts[$key] -replace '\|', '\|')
  }
  $EndMarker
}

function Write-Lines([string]$Path, $Lines) {
  [IO.File]::WriteAllText($Path, (($Lines -join "`n") + "`n"), $Utf8)
}

# Writes the block into the entry file, replacing the existing block if there is one.
function Write-Entry([string]$Entry, $Block) {
  New-Item -ItemType Directory -Force -Path (Split-Path $Entry -Parent) | Out-Null
  if (-not (Test-Path $Entry)) {
    Write-Lines $Entry $Block
    return
  }
  $lines = @(Read-Lines $Entry)
  if ($lines -contains $BeginMarker -and $lines -contains $EndMarker) {
    $result = @()
    $skipping = $false
    foreach ($line in $lines) {
      if ($line -eq $BeginMarker) { $result += $Block; $skipping = $true; continue }
      if ($skipping -and $line -eq $EndMarker) { $skipping = $false; continue }
      if (-not $skipping) { $result += $line }
    }
    Write-Lines $Entry $result
  } else {
    [Console]::Error.WriteLine("warning: $($Entry.Substring($ProjectDir.Length + 1)) has no generated block; appending one")
    Write-Lines $Entry ($lines + @('') + $Block)
  }
}

foreach ($a in $agents) {
  $conf = @{}
  foreach ($line in (Read-Lines (Join-Path $RepoRoot "agents/$a/agent.conf"))) {
    if ($line -match '^\s*#') { continue }
    if ($line -match '^([^=]+)=(.*)$') { $conf[$Matches[1]] = $Matches[2] }
  }
  if (-not $conf.ContainsKey('entry') -or -not $conf.ContainsKey('skills_dir')) {
    Fail "agents/$a/agent.conf needs entry and skills_dir"
  }

  Write-Entry (Join-Path $ProjectDir $conf.entry) @(Get-BlockLines $a)
  Write-Output "${a}: wrote $($conf.entry)"

  foreach ($s in $skills) {
    $dest = Join-Path $ProjectDir "$($conf.skills_dir)/$s"
    if (Test-Path $dest) { Remove-Item -Recurse -Force $dest }
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    Copy-Item -Recurse -Force (Join-Path $RepoRoot "skills/$s/*") $dest
    Get-ChildItem $dest -Recurse -File -Filter '.gitkeep' -Force | Remove-Item -Force
    Write-Output "${a}: copied skill $s to $($conf.skills_dir)/$s"
  }
}
