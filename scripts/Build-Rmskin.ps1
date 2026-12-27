#Requires -Version 5.1
<#
.SYNOPSIS
Builds the Win11 Widgets .rmskin package atomically with validation.

.DESCRIPTION
Validates the skin tree, refuses configured weather data, builds into a temporary
package in the destination folder, verifies metadata, contents and footer, then
replaces the destination package only on success.

.PARAMETER RepoRoot
Repository root used to locate the skin tree and version.txt.

.PARAMETER OutputPath
Destination .rmskin path. Defaults to dist\Win11 Widgets_<version>.rmskin.

.PARAMETER Version
Optional version override. Must match version.txt.

.PARAMETER LayoutName
Layout name under packaging\ to include in the package.

.PARAMETER SkipLint
Skips Lint-Skins.ps1 for callers that already ran it.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = '',
    [string]$OutputPath = '',
    [string]$Version = '',
    [string]$LayoutName = 'Win11 Widgets Starter',
    [switch]$SkipLint
)

$ErrorActionPreference = 'Stop'
if (-not $RepoRoot) { $RepoRoot = Split-Path -Parent $PSScriptRoot }
$RepoRoot = [System.IO.Path]::GetFullPath($RepoRoot).TrimEnd('\', '/')

$skinFolder = Join-Path $RepoRoot 'Win11 Widgets'
$layoutFile = Join-Path $RepoRoot (Join-Path 'packaging' (Join-Path $LayoutName 'Rainmeter.ini'))
if (-not (Test-Path -LiteralPath $skinFolder)) { throw "Skin folder not found: $skinFolder" }
if (-not (Test-Path -LiteralPath $layoutFile)) { throw "Starter layout not found: $layoutFile" }

$versionFromFile = (Get-Content -LiteralPath (Join-Path $RepoRoot 'version.txt') -Raw).Trim()
if ($versionFromFile -notmatch '^\d+\.\d+\.\d+$') { throw "version.txt must contain a semantic version (found '$versionFromFile')." }
if (-not $Version) { $Version = $versionFromFile }
if ($Version -ne $versionFromFile) { throw "Version argument ($Version) does not match version.txt ($versionFromFile)" }

if (-not $SkipLint) {
    & (Join-Path $PSScriptRoot 'Lint-Skins.ps1') -RepoRoot $RepoRoot
    if ($LASTEXITCODE -ne 0) { throw 'Lint failed; aborting package build.' }
}

if (-not $OutputPath) {
    $dist = Join-Path $RepoRoot 'dist'
    if (-not (Test-Path -LiteralPath $dist)) { New-Item -ItemType Directory -Path $dist -Force | Out-Null }
    $OutputPath = Join-Path $dist ("Win11 Widgets_{0}.rmskin" -f $Version)
}
$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)
$outputDir = Split-Path -Parent $OutputPath
if ($outputDir -and -not (Test-Path -LiteralPath $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

# Refuse to package personal weather configuration.
$weatherPath = Join-Path $skinFolder '@Resources\Weather\WeatherSettings.ini'
if (-not (Test-Path -LiteralPath $weatherPath)) { throw "Weather settings not found: $weatherPath" }
$weatherText = [System.IO.File]::ReadAllText($weatherPath)
if ($weatherText -notmatch '(?m)^WeatherConfigured=0\s*$') {
    throw 'WeatherConfigured must be 0 in the source tree before packaging. Keep personal locations out of the .rmskin.'
}

# Copy only expected skin content. Unsupported or hidden files fail loudly instead of leaking into the package.
$allowedExtensions = @('.ini', '.inc', '.txt')
$sourceFiles = @(Get-ChildItem -LiteralPath $skinFolder -Recurse -File -Force | Sort-Object FullName)
$unexpected = @($sourceFiles | Where-Object {
    $_.Extension.ToLowerInvariant() -notin $allowedExtensions -or $_.Name.StartsWith('.') -or $_.Name.StartsWith('~')
})
if ($unexpected.Count -gt 0) {
    $list = ($unexpected | ForEach-Object { $_.FullName.Substring($skinFolder.Length + 1) }) -join ', '
    throw "Unexpected file(s) under Win11 Widgets: $list"
}

$staging = Join-Path ([System.IO.Path]::GetTempPath()) ("win11-widgets-rmskin-" + [Guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $staging -Force | Out-Null
$tempOutput = Join-Path $outputDir (".{0}.{1}.tmp" -f [System.IO.Path]::GetFileName($OutputPath), [Guid]::NewGuid().ToString('N'))

function Test-BuiltPackage([string]$PackagePath) {
    $bytes = [System.IO.File]::ReadAllBytes($PackagePath)
    if ($bytes.Length -lt 17) { throw 'Package is too small.' }
    $footerOffset = $bytes.Length - 16
    $zipLength = [BitConverter]::ToInt64($bytes, $footerOffset)
    $flags = $bytes[$footerOffset + 8]
    $signature = [System.Text.Encoding]::ASCII.GetString($bytes, $footerOffset + 9, 7)
    if ($zipLength -ne ($bytes.Length - 16)) { throw 'Package footer size does not match the file length.' }
    if ($flags -ne 0) { throw 'Package footer flags are not zero.' }
    if ($signature -ne "RMSKIN`0") { throw 'Package footer RMSKIN signature is invalid.' }

    $zipBytes = New-Object byte[] $zipLength
    [Array]::Copy($bytes, 0, $zipBytes, 0, [int]$zipLength)
    $zipStream = New-Object System.IO.MemoryStream(,$zipBytes)
    Add-Type -AssemblyName System.IO.Compression
    $zip = New-Object System.IO.Compression.ZipArchive($zipStream, [System.IO.Compression.ZipArchiveMode]::Read, $false)
    try {
        $entries = @{}
        foreach ($entry in $zip.Entries) {
            if ($entries.ContainsKey($entry.FullName)) { throw "Duplicate package entry: $($entry.FullName)" }
            $entries[$entry.FullName] = $entry
        }
        $expectedEntries = @($sourceFiles | ForEach-Object { 'Skins/Win11 Widgets/' + $_.FullName.Substring($skinFolder.Length + 1).Replace('\', '/') })
        $expectedEntries += 'RMSKIN.ini'
        $expectedEntries += ('Layouts/{0}/Rainmeter.ini' -f $LayoutName)
        if ($entries.Count -ne $expectedEntries.Count) { throw "Package entry count mismatch: expected $($expectedEntries.Count), found $($entries.Count)." }
        foreach ($name in $expectedEntries) {
            if (-not $entries.ContainsKey($name)) { throw "Missing package entry: $name" }
        }

        $reader = New-Object System.IO.StreamReader($entries['RMSKIN.ini'].Open(), [System.Text.Encoding]::UTF8, $true)
        try { $rmskinText = $reader.ReadToEnd() } finally { $reader.Dispose() }
        foreach ($expectedLine in @("Name=Win11 Widgets", "Version=$Version", "LoadType=Layout", "Load=$LayoutName", "MinimumRainmeter=5.0.1")) {
            if ($rmskinText -notmatch ('(?m)^' + [regex]::Escape($expectedLine) + '\s*$')) { throw "RMSKIN.ini missing or incorrect: $expectedLine" }
        }
        $variableFiles = [regex]::Match($rmskinText, '(?m)^VariableFiles=(.*)$').Groups[1].Value
        foreach ($vf in @('Win11 Widgets\@Resources\variables.ini', 'Win11 Widgets\@Resources\Settings\dateTime.ini', 'Win11 Widgets\@Resources\Settings\disks.ini', 'Win11 Widgets\@Resources\Weather\WeatherSettings.ini')) {
            if ($variableFiles -notlike "*$vf*") { throw "VariableFiles is missing $vf." }
        }
        foreach ($required in @(
            'Skins/Win11 Widgets/@Resources/Weather/weatherMeasures.inc',
            'Skins/Win11 Widgets/@Resources/Weather/WeatherSettings.ini',
            'Skins/Win11 Widgets/@Resources/LICENSE.txt',
            'Skins/Win11 Widgets/@Resources/CREDITS.txt'
        )) {
            if (-not $entries.ContainsKey($required)) { throw "Required package file missing: $required" }
        }
        $weatherReader = New-Object System.IO.StreamReader($entries['Skins/Win11 Widgets/@Resources/Weather/WeatherSettings.ini'].Open(), [System.Text.Encoding]::UTF8, $true)
        try { $weatherEntryText = $weatherReader.ReadToEnd() } finally { $weatherReader.Dispose() }
        if ($weatherEntryText -notmatch '(?m)^WeatherConfigured=0\s*$') { throw 'Package contains configured weather data.' }

        $layoutEntry = $entries["Layouts/$LayoutName/Rainmeter.ini"]
        $layoutReader = New-Object System.IO.StreamReader($layoutEntry.Open(), [System.Text.Encoding]::UTF8, $true)
        try { $layoutEntryText = $layoutReader.ReadToEnd() } finally { $layoutReader.Dispose() }
        Assert-PackageLayoutText $layoutEntryText
    }
    finally {
        $zip.Dispose()
        $zipStream.Dispose()
    }
}

function Assert-PackageLayoutText([string]$layoutText) {
    $layoutMatches = [regex]::Matches($layoutText, '(?ms)^\[(?<section>[^\]]+)\]\s*\r?\n(?<body>.*?)(?=\r?\n\[|\z)')
    if ($layoutMatches.Count -eq 0) { throw 'Starter layout contains no skin sections.' }
    foreach ($m in $layoutMatches) {
        $section = $m.Groups['section'].Value.Trim()
        if ($section -notmatch '^Win11 Widgets\\') { continue }
        $active = [regex]::Match($m.Groups['body'].Value, '(?m)^Active=(\d+)\s*$')
        if (-not $active.Success) { throw "Layout section [$section] is missing a positive Active index." }
        $activeIndex = [int]$active.Groups[1].Value
        if ($activeIndex -lt 1) { throw "Layout section [$section] has Active=0." }
        $configFolder = Join-Path $skinFolder ($section.Substring('Win11 Widgets\'.Length))
        if (-not (Test-Path -LiteralPath $configFolder)) { throw "Layout section [$section] references missing config folder: $configFolder" }
        $variantFiles = @(Get-ChildItem -LiteralPath $configFolder -Filter '*.ini' -File | Sort-Object Name)
        if ($activeIndex -gt $variantFiles.Count) { throw "Layout section [$section] Active=$activeIndex exceeds $($variantFiles.Count) variants." }
        $selected = $variantFiles[$activeIndex - 1]
        if ($selected.BaseName -notmatch '-Medium$') { throw "Layout section [$section] selects $($selected.Name), expected a Medium variant." }
    }
}

try {
    $stageSkins = Join-Path $staging 'Skins'
    $stageRoot = Join-Path $stageSkins 'Win11 Widgets'
    New-Item -ItemType Directory -Path $stageRoot -Force | Out-Null
    foreach ($file in $sourceFiles) {
        $rel = $file.FullName.Substring($skinFolder.Length + 1)
        $dest = Join-Path $stageRoot $rel
        $destDir = Split-Path -Parent $dest
        if (-not (Test-Path -LiteralPath $destDir)) { New-Item -ItemType Directory -Path $destDir -Force | Out-Null }
        Copy-Item -LiteralPath $file.FullName -Destination $dest -Force
    }

    $stageLayoutDir = Join-Path $staging (Join-Path 'Layouts' $LayoutName)
    New-Item -ItemType Directory -Path $stageLayoutDir -Force | Out-Null
    Copy-Item -LiteralPath $layoutFile -Destination (Join-Path $stageLayoutDir 'Rainmeter.ini') -Force

    $rmskinIni = @"
[rmskin]
Name=Win11 Widgets
Author=TJ Markham, MinhThienDX, Griffin Baxter
Version=$Version
LoadType=Layout
Load=$LayoutName
MinimumRainmeter=5.0.1
VariableFiles=Win11 Widgets\@Resources\variables.ini | Win11 Widgets\@Resources\Settings\dateTime.ini | Win11 Widgets\@Resources\Settings\disks.ini | Win11 Widgets\@Resources\Weather\WeatherSettings.ini
"@
    $rmskinIniPath = Join-Path $staging 'RMSKIN.ini'
    [System.IO.File]::WriteAllText($rmskinIniPath, ($rmskinIni -replace "`r?`n", "`r`n"), (New-Object System.Text.UTF8Encoding($false)))

    Add-Type -AssemblyName System.IO.Compression
    Add-Type -AssemblyName System.IO.Compression.FileSystem

    $zipStreamOut = [System.IO.File]::Open($tempOutput, [System.IO.FileMode]::Create)
    try {
        $zipOut = New-Object System.IO.Compression.ZipArchive($zipStreamOut, [System.IO.Compression.ZipArchiveMode]::Create, $false)
        try {
            $files = Get-ChildItem -LiteralPath $staging -Recurse -File | Sort-Object FullName
            foreach ($file in $files) {
                $rel = $file.FullName.Substring($staging.Length).TrimStart('\').Replace('\', '/')
                [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zipOut, $file.FullName, $rel, [System.IO.Compression.CompressionLevel]::Optimal)
            }
        }
        finally {
            $zipOut.Dispose()
        }
    }
    finally {
        $zipStreamOut.Dispose()
    }

    # Rainmeter .rmskin footer (16 bytes): int64 package size, byte flags=0, char key[7]="RMSKIN\0"
    $zipSize = (Get-Item -LiteralPath $tempOutput).Length
    $footer = New-Object System.IO.MemoryStream
    $writer = New-Object System.IO.BinaryWriter($footer)
    $writer.Write([int64]$zipSize)
    $writer.Write([byte]0)
    $writer.Write([System.Text.Encoding]::ASCII.GetBytes("RMSKIN"))
    $writer.Write([byte]0)
    $writer.Flush()
    $footerBytes = $footer.ToArray()
    $writer.Dispose()
    $footer.Dispose()
    if ($footerBytes.Length -ne 16) { throw 'Internal error: footer must be 16 bytes.' }

    $appendStream = [System.IO.File]::Open($tempOutput, [System.IO.FileMode]::Append, [System.IO.FileAccess]::Write)
    try {
        $appendStream.Write($footerBytes, 0, $footerBytes.Length)
    }
    finally {
        $appendStream.Dispose()
    }
    if ((Get-Item -LiteralPath $tempOutput).Length -ne ($zipSize + 16)) { throw 'Internal error: package footer size mismatch.' }

    # Validate the package before it can replace an existing good build.
    Assert-PackageLayoutText ([System.IO.File]::ReadAllText($layoutFile))
    Test-BuiltPackage $tempOutput

    if (Test-Path -LiteralPath $OutputPath) {
        [System.IO.File]::Replace($tempOutput, $OutputPath, [NullString]::Value)
    }
    else {
        Move-Item -LiteralPath $tempOutput -Destination $OutputPath
    }
    $finalSize = (Get-Item -LiteralPath $OutputPath).Length
    Write-Host "Built $OutputPath ($finalSize bytes, version $Version)"
}
finally {
    if (Test-Path -LiteralPath $tempOutput) { Remove-Item -LiteralPath $tempOutput -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue }
}
