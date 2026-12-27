#Requires -Version 5.1
<#
.SYNOPSIS
Lints the Win11 Widgets Rainmeter skin suite.

.DESCRIPTION
Validates UTF-8 encoding and line endings, INI syntax, duplicate sections and
options, include graphs, skin resource paths, variable references, MeterStyle
and MeasureName references, and version metadata consistency. Content and
design policies are documented in docs\DESIGN.md.

.PARAMETER RepoRoot
Repository root containing Win11 Widgets. Relative paths are resolved against
the current PowerShell location.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = ''
)

$ErrorActionPreference = 'Stop'
if (-not $RepoRoot) { $RepoRoot = Split-Path -Parent $PSScriptRoot }
$RepoRoot = [System.IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')
$skinRoot = Join-Path $RepoRoot 'Win11 Widgets'
$resources = Join-Path $skinRoot '@Resources'

$errors = New-Object System.Collections.Generic.List[string]
function Add-Error([string]$message) { $script:errors.Add($message) }

if (-not (Test-Path -LiteralPath $skinRoot)) {
    Write-Error "Skin root not found: $skinRoot"
    exit 1
}

$allFiles = @(Get-ChildItem -LiteralPath $skinRoot -Recurse -File | Where-Object { $_.Extension -in '.ini', '.inc' } | Sort-Object FullName)
$fileInfo = @{}
$utf8Strict = New-Object System.Text.UTF8Encoding($false, $true)

function Get-RelativePath([string]$fullPath) {
    $fullPath.Substring($skinRoot.Length).TrimStart('\')
}

# ---------------------------------------------------------------------------
# 1. Parse every file and check encoding, INI syntax and duplicates
# ---------------------------------------------------------------------------
foreach ($file in $allFiles) {
    $full = $file.FullName
    $rel = Get-RelativePath $full
    try {
        $bytes = [System.IO.File]::ReadAllBytes($full)
        if ($bytes.Length -ge 2 -and (($bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) -or ($bytes[0] -eq 0xFE -and $bytes[1] -eq 0xFF))) {
            Add-Error "$rel : skin files must be UTF-8 without BOM (found UTF-16 BOM)"
        }
        if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
            Add-Error "$rel : skin files must be UTF-8 without BOM"
        }
        $fileText = $utf8Strict.GetString($bytes)
        if ($fileText -match '(?<!\r)\n') { Add-Error "$rel : line endings must be CRLF (found bare LF)" }
        if ($fileText -match '\r(?!\n)') { Add-Error "$rel : line endings must be CRLF (found bare CR)" }
        $lines = $fileText -split "`r?`n"
    }
    catch {
        Add-Error "$rel : cannot read skin text as UTF-8 ($($_.Exception.Message))"
        continue
    }

    $info = @{
        Path = $full
        Rel = $rel
        Sections = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
        Variables = @{}
        Includes = New-Object System.Collections.Generic.List[string]
        Options = New-Object System.Collections.Generic.List[object]
    }

    $section = $null
    $sectionOptionKeys = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $lineNo = $i + 1
        $raw = $lines[$i]
        $line = $raw.Trim()
        if ($line -eq '' -or $line.StartsWith(';')) { continue }

        if ($line.StartsWith('[')) {
            if ($line -notmatch '^\[([^\[\]]+)\]$') {
                Add-Error "$rel`:$lineNo malformed section header: $line"
                continue
            }
            $section = $Matches[1].Trim()
            $sectionOptionKeys = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
            if (-not $info.Sections.Add($section)) {
                Add-Error "$rel`:$lineNo duplicate section [$section] in the same file"
            }
            continue
        }

        if ($line -notmatch '^([^=]+?)=(.*)$') {
            Add-Error "$rel`:$lineNo malformed line (expected Key=Value): $line"
            continue
        }

        $key = $Matches[1].Trim()
        $value = $Matches[2]
        if ($null -eq $section) {
            Add-Error "$rel`:$lineNo option outside of a section: $key"
            continue
        }
        if (-not $sectionOptionKeys.Add($key)) {
            Add-Error "$rel`:$lineNo duplicate option '$key' in section [$section]"
        }

        $info.Options.Add([PSCustomObject]@{ Section = $section; Key = $key; Value = $value; Line = $lineNo })
        if ($section -ieq 'Variables') {
            $info.Variables[$key] = $value
        }
        if ($key -match '^@Include\d*$') {
            $info.Includes.Add($value)
        }
    }

    $fileInfo[$full] = $info
}

# ---------------------------------------------------------------------------
# 2. Resolve @Include graph and helper functions
# ---------------------------------------------------------------------------
function Resolve-IncludePath([string]$fromFile, [string]$rawValue) {
    $value = $rawValue.Trim()
    if ($value.StartsWith('"') -and $value.EndsWith('"') -and $value.Length -ge 2) {
        $value = $value.Substring(1, $value.Length - 2)
    }
    $value = $value -replace '#@#', ($resources + '\')
    $value = $value -replace '#CURRENTPATH#', ((Split-Path -Parent $fromFile) + '\')
    if ($value.Contains('#')) { return $null }
    if (-not [System.IO.Path]::IsPathRooted($value)) {
        $value = Join-Path (Split-Path -Parent $fromFile) $value
    }
    return [System.IO.Path]::GetFullPath($value)
}

function Get-IncludeClosure([string]$rootFile) {
    $visited = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $ordered = New-Object System.Collections.Generic.List[object]
    $stack = New-Object System.Collections.Generic.Stack[string]
    $stack.Push($rootFile)
    while ($stack.Count -gt 0) {
        $current = $stack.Pop()
        if ($visited.Contains($current)) { continue }
        [void]$visited.Add($current)
        if (-not $fileInfo.ContainsKey($current)) {
            if (-not (Test-Path -LiteralPath $current)) {
                Add-Error "$(Get-RelativePath $rootFile) : included file not found: $current"
            }
            continue
        }
        $info = $fileInfo[$current]
        $ordered.Add($info)
        foreach ($inc in $info.Includes) {
            $resolved = Resolve-IncludePath $info.Path $inc
            if ($null -eq $resolved) {
                Add-Error "$($info.Rel) : cannot resolve include: $inc"
                continue
            }
            if (-not (Test-Path -LiteralPath $resolved)) {
                Add-Error "$($info.Rel) : include target not found: $inc"
                continue
            }
            $stack.Push($resolved)
        }
    }
    return $ordered
}

$builtinVariables = @(
    'CRLF', '@', 'CURRENTPATH', 'CURRENTCONFIG', 'CURRENTCONFIGX', 'CURRENTCONFIGY',
    'CURRENTCONFIGWIDTH', 'CURRENTCONFIGHEIGHT', 'CURRENTFILE', 'CURRENTFOLDER',
    'CURRENTSECTION', 'ROOTCONFIG', 'ROOTCONFIGPATH', 'SKINSPATH', 'SETTINGSPATH',
    'PROGRAMDRIVE', 'SCREENAREAX', 'SCREENAREAY', 'SCREENAREAWIDTH', 'SCREENAREAHEIGHT',
    'WORKAREAX', 'WORKAREAY', 'WORKAREAWIDTH', 'WORKAREAHEIGHT', 'APPVERSION',
    'MOUSEX', 'MOUSEY', 'PADDING'
)
$builtinPattern = '^(?i)(' + (($builtinVariables | ForEach-Object { [regex]::Escape($_) }) -join '|') + ')$'

function Test-KnownVariable([string]$name, $vars) {
    if ($name -match $builtinPattern) { return $true }
    return $vars.ContainsKey($name)
}

# ---------------------------------------------------------------------------
# 3. Validate each root skin file
# ---------------------------------------------------------------------------
$rootSkins = @($allFiles | Where-Object { $_.FullName -notlike "$resources\*" -and $_.Extension -eq '.ini' })
if ($rootSkins.Count -eq 0) { Add-Error 'No root skin .ini files found under Win11 Widgets' }

$versionFile = (Get-Content -LiteralPath (Join-Path $RepoRoot 'version.txt') -Raw).Trim()
$globalVarsFile = $fileInfo[(Join-Path $resources 'variables.ini')]
if ($globalVarsFile) {
    if ($globalVarsFile.Variables['Version'] -ne $versionFile) {
        Add-Error "variables.ini Version ($($globalVarsFile.Variables['Version'])) does not match version.txt ($versionFile)"
    }
}
else {
    Add-Error 'Missing @Resources\variables.ini'
}

foreach ($skin in $rootSkins) {
    $rel = Get-RelativePath $skin.FullName
    $closure = Get-IncludeClosure $skin.FullName
    if ($closure.Count -eq 0) { continue }

    $sections = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    $vars = @{}
    foreach ($info in $closure) {
        foreach ($s in $info.Sections) { [void]$sections.Add($s) }
        foreach ($k in $info.Variables.Keys) { $vars[$k] = $info.Variables[$k] }
    }

    $hasMetadata = $false
    $metadataVersion = $null

    foreach ($info in $closure) {
        foreach ($opt in $info.Options) {
            if ($opt.Section -ieq 'Metadata') {
                $hasMetadata = $true
                if ($opt.Key -ieq 'Version') { $metadataVersion = $opt.Value.Trim() }
            }
            if ($opt.Key -match '^@Include\d*$') { continue }

            $line = $opt.Value
            $nestedMatches = [regex]::Matches($line, '#([A-Za-z0-9_]+)\[#([A-Za-z0-9_]+)#\]#')
            foreach ($m in $nestedMatches) {
                if (-not (Test-KnownVariable $m.Groups[1].Value $vars)) {
                    Add-Error "$rel : undefined variable #$($m.Groups[1].Value)# referenced in [$($opt.Section)] $($opt.Key) (line $($opt.Line) of $($info.Rel))"
                }
                if (-not (Test-KnownVariable $m.Groups[2].Value $vars)) {
                    Add-Error "$rel : undefined variable #$($m.Groups[2].Value)# referenced in [$($opt.Section)] $($opt.Key) (line $($opt.Line) of $($info.Rel))"
                }
            }
            $nestedNewMatches = [regex]::Matches($line, '\[#([A-Za-z0-9_]+)\[#([A-Za-z0-9_]+)\]\]')
            foreach ($m in $nestedNewMatches) {
                $baseName = $m.Groups[1].Value
                $indexName = $m.Groups[2].Value
                if (-not (Test-KnownVariable $indexName $vars)) {
                    Add-Error "$rel : undefined variable #$indexName# referenced in [$($opt.Section)] $($opt.Key) (line $($opt.Line) of $($info.Rel))"
                    continue
                }
                $indexValue = [string]$vars[$indexName]
                if (-not (Test-KnownVariable ($baseName + $indexValue) $vars)) {
                    Add-Error "$rel : nested variable [#$baseName[#$indexName]] resolves to undefined variable '$($baseName + $indexValue)' in [$($opt.Section)] $($opt.Key)"
                }
            }
            $stripped = [regex]::Replace($line, '#([A-Za-z0-9_]+)\[#([A-Za-z0-9_]+)#\]#', '')
            $stripped = [regex]::Replace($stripped, '\[#[A-Za-z0-9_]+\[#[A-Za-z0-9_]+\]\]', '')
            $matches = [regex]::Matches($stripped, '#([A-Za-z0-9_]+)#')
            foreach ($m in $matches) {
                $name = $m.Groups[1].Value
                if (-not (Test-KnownVariable $name $vars)) {
                    Add-Error "$rel : undefined variable #$name# referenced in [$($opt.Section)] $($opt.Key) (line $($opt.Line) of $($info.Rel))"
                }
            }

            if ($opt.Key -ieq 'MeterStyle') {
                foreach ($style in ($opt.Value -split '\|')) {
                    $s = $style.Trim()
                    if ($s -and -not $s.Contains('#')) {
                        if (-not $sections.Contains($s)) {
                            Add-Error "$rel : unknown MeterStyle '$s' in [$($opt.Section)]"
                        }
                    }
                }
            }

            if ($opt.Key -match '^MeasureName\d*$') {
                $measure = $opt.Value.Trim()
                if ($measure -and -not $measure.Contains('#') -and -not $measure.Contains('%')) {
                    if (-not $sections.Contains($measure)) {
                        Add-Error "$rel : unknown $($opt.Key) '$measure' in [$($opt.Section)]"
                    }
                }
            }

            if ($opt.Key -notmatch '^@Include') {
                $resMatches = [regex]::Matches($opt.Value, '#@#([^"\]\s]+)')
                foreach ($rm in $resMatches) {
                    $sub = $rm.Groups[1].Value -replace '\\$', ''
                    $target = Join-Path $resources $sub
                    if (-not (Test-Path -LiteralPath $target)) {
                        Add-Error "$rel : #@# path does not exist: $sub (in [$($opt.Section)] $($opt.Key))"
                    }
                }
            }
        }
    }

    if (-not $hasMetadata) {
        Add-Error "$rel : missing [Metadata] section"
    }
    elseif ($metadataVersion -ne $versionFile) {
        Add-Error "$rel : Metadata Version ($metadataVersion) does not match version.txt ($versionFile)"
    }
}

# ---------------------------------------------------------------------------
# 4. Report
# ---------------------------------------------------------------------------
foreach ($e in $errors) { Write-Host "ERROR $e" -ForegroundColor Red }
Write-Host ("Lint checked {0} skin files across {1} .ini/.inc files." -f $rootSkins.Count, $allFiles.Count)
if ($errors.Count -gt 0) {
    Write-Host ("Lint failed with {0} error(s)." -f $errors.Count) -ForegroundColor Red
    exit 1
}
Write-Host 'Lint passed.' -ForegroundColor Green
exit 0
