# Verifies the blueprint structure. Exit 0: all conditions met. Exit 1: names what is missing.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$problems = New-Object System.Collections.Generic.List[string]

$folders = 'deliverables','versions','sources','examples','drafts'
$dirs = $folders + @('.gemini','docs/adr','templates','scripts','.github/workflows')
$files = @('AGENTS.md','CLAUDE.md','.gemini/settings.json','README.md','CHANGELOG.md','SOURCES.md','TEMPLATE_VERSION','.gitignore','LICENSE',
    'templates/SPEC_TEMPLATE.md','templates/VERSION_NOTES.md','scripts/check-structure.ps1','.github/workflows/ci.yml',
    '.github/PULL_REQUEST_TEMPLATE.md','plugin/.claude-plugin/plugin.json','plugin/skills/logic-agent/SKILL.md')
$files += $folders | ForEach-Object { "$_/README.md" }

foreach ($d in $dirs) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $d) -PathType Container)) { $problems.Add("missing directory: $d") }
}
foreach ($f in $files) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $f) -PathType Leaf)) { $problems.Add("missing file: $f") }
}

function Test-Lines([string]$File, [string[]]$Patterns) {
    $path = Join-Path $root $File
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { return }
    $text = [string](Get-Content -LiteralPath $path -Raw -Encoding UTF8)
    foreach ($p in $Patterns) {
        if ($text -cnotmatch $p) { $problems.Add("$File lacks: $p") }
    }
}
function Get-Headings([string]$Level, [string[]]$Titles) {
    foreach ($t in $Titles) { "(?m)^$Level $([regex]::Escape($t))\s*$" }
}

Test-Lines 'README.md' (Get-Headings '##' 'Project overview','Target LLM compatibility','Usage guide','Directory map')
Test-Lines 'CHANGELOG.md' (Get-Headings '###' 'Version delta','Architectural rationale','Resolved issues')
Test-Lines 'SOURCES.md' @((Get-Headings '##' 'Source index'), '(?m)^\| ID \| source \| location \| used in \|\s*$')
Test-Lines 'templates/SPEC_TEMPLATE.md' (Get-Headings '##' 'Roles','Constraints','I/O contracts','Failure handling')
Test-Lines 'CLAUDE.md' @('\A@AGENTS\.md\s*\z')
Test-Lines '.gemini/settings.json' @('"AGENTS\.md"')

# The definition at the end of SKILL.md must be identical to the approved one; only line endings may differ.
$skill = Join-Path $root 'plugin/skills/logic-agent/SKILL.md'
$definitions = @(Get-ChildItem -Path (Join-Path $root 'deliverables') -Filter '*.md' -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -cne 'README.md' })
if ($definitions.Count -ne 1) {
    $problems.Add("deliverables: expected one definition file, found $($definitions.Count)")
} elseif (Test-Path -LiteralPath $skill -PathType Leaf) {
    $approved = [System.IO.File]::ReadAllText($definitions[0].FullName).Replace("`r`n", "`n")
    $text = [System.IO.File]::ReadAllText($skill).Replace("`r`n", "`n")
    $match = [regex]::Match($text, '(?s)\n## Logic Agent definition\n\n```text\n(.*)```\s*\z')
    if (-not $match.Success) {
        $problems.Add('plugin/skills/logic-agent/SKILL.md lacks the definition block at its end')
    } elseif (-not $match.Groups[1].Value.Equals($approved)) {
        $problems.Add("plugin/skills/logic-agent/SKILL.md: the definition differs from deliverables/$($definitions[0].Name)")
    }
}

if ($problems.Count -gt 0) {
    $problems | ForEach-Object { Write-Output "[FAIL] $_" }
    Write-Output "RESULT: failed - $($problems.Count) problem(s)."
    exit 1
}
Write-Output "RESULT: structure check passed."
exit 0
