$ErrorActionPreference = 'Stop'

$iconDir = Split-Path $PSScriptRoot -Parent
$sourceDir = Join-Path $iconDir 'source'
$exportDir = Join-Path $iconDir 'export'
$chromePath = $null
$candidates = @()

if ($env:ProgramFiles) {
    $candidates += Join-Path $env:ProgramFiles 'Google\Chrome\Application\chrome.exe'
}
if (${env:ProgramFiles(x86)}) {
    $candidates += Join-Path ${env:ProgramFiles(x86)} 'Google\Chrome\Application\chrome.exe'
}

foreach ($candidate in $candidates) {
    if (Test-Path -LiteralPath $candidate) {
        $chromePath = $candidate
        break
    }
}

if (-not $chromePath) {
    $chromeCommand = Get-Command chrome.exe -ErrorAction SilentlyContinue
    if ($chromeCommand) {
        $chromePath = $chromeCommand.Source
    }
}

if (-not $chromePath) {
    throw 'Google Chrome was not found. Install Chrome or add chrome.exe to PATH.'
}

New-Item -ItemType Directory -Force -Path $exportDir | Out-Null

function Export-Svg([string]$svgPath, [string]$pngPath) {
    $resolvedSvg = (Resolve-Path -LiteralPath $svgPath).Path
    $url = ([System.Uri]::new($resolvedSvg)).AbsoluteUri

    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & $chromePath --headless --disable-gpu --hide-scrollbars `
            --default-background-color=00000000 --window-size=1024,1024 `
            "--screenshot=$pngPath" $url 2>&1 | Out-Null
        $chromeExitCode = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $previousPreference
    }

    if ($chromeExitCode -ne 0 -or -not (Test-Path -LiteralPath $pngPath)) {
        throw "Chrome could not export '$svgPath' to '$pngPath'."
    }
}

Export-Svg (Join-Path $sourceDir 'icon.svg') (Join-Path $exportDir 'b-fresh-fridge.png')
Export-Svg (Join-Path $sourceDir 'foreground.svg') (Join-Path $exportDir 'foreground.png')

Get-ChildItem -LiteralPath $exportDir -Filter '*.png' |
    Sort-Object Name |
    ForEach-Object { "$($_.Name): $((Get-Item -LiteralPath $_.FullName).Length) bytes" }
