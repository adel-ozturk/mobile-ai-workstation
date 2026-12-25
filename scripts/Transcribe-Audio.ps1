<#
.SYNOPSIS
    Transcribes any local audio or video file using whisper.cpp (large-v3-turbo-q5_0) and FFmpeg.
.DESCRIPTION
    Converts the input file to 16 kHz mono WAV via FFmpeg (in a temporary file), runs whisper-cli.exe,
    writes a .txt transcript (and optional .srt subtitles), and optionally copies the text to the clipboard.
.EXAMPLE
    .\Transcribe-Audio.ps1 -InputFile "C:\path\to\meeting.m4a"
    .\Transcribe-Audio.ps1 -InputFile "lecture.mp4" -Language de -Srt -Clipboard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [string]$Language = "auto",

    [string]$OutDir = "",

    [string]$ModelPath = "",

    [string]$WhisperCli = "",

    [int]$Threads = 8,

    [switch]$Srt,

    [switch]$Clipboard
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Refresh PATH in case ffmpeg was installed in a newer session
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found on PATH. Install with: winget install --id Gyan.FFmpeg -e"
}

if ([string]::IsNullOrWhiteSpace($WhisperCli)) {
    $candidates = @(
        (Join-Path $PSScriptRoot "..\whisper\Release\whisper-cli.exe"),
        (Join-Path $PSScriptRoot "whisper\Release\whisper-cli.exe")
    )
    $WhisperCli = ($candidates | Where-Object { Test-Path -LiteralPath <#
.SYNOPSIS
    Transcribes any local audio or video file using whisper.cpp (large-v3-turbo-q5_0) and FFmpeg.
.DESCRIPTION
    Converts the input file to 16 kHz mono WAV via FFmpeg (in a temporary file), runs whisper-cli.exe,
    writes a .txt transcript (and optional .srt subtitles), and optionally copies the text to the clipboard.
.EXAMPLE
    .\Transcribe-Audio.ps1 -InputFile "C:\path\to\meeting.m4a"
    .\Transcribe-Audio.ps1 -InputFile "lecture.mp4" -Language de -Srt -Clipboard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [string]$Language = "auto",

    [string]$OutDir = "",

    [string]$ModelPath = "",

    [string]$WhisperCli = "",

    [int]$Threads = 8,

    [switch]$Srt,

    [switch]$Clipboard
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Refresh PATH in case ffmpeg was installed in a newer session
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found on PATH. Install with: winget install --id Gyan.FFmpeg -e"
}

$whisperCli = Join-Path $PSScriptRoot "whisper\Release\whisper-cli.exe"
if (-not (Test-Path -LiteralPath $whisperCli)) {
    throw "whisper-cli.exe not found at: $whisperCli"
}

if ([string]::IsNullOrWhiteSpace($ModelPath)) {
        $modelCandidates = @(
        (Join-Path $PSScriptRoot "..\whisper\models\ggml-large-v3-turbo-q5_0.bin"),
        (Join-Path $PSScriptRoot "whisper\models\ggml-large-v3-turbo-q5_0.bin")
    )
    $ModelPath = ($modelCandidates | Where-Object { Test-Path -LiteralPath <#
.SYNOPSIS
    Transcribes any local audio or video file using whisper.cpp (large-v3-turbo-q5_0) and FFmpeg.
.DESCRIPTION
    Converts the input file to 16 kHz mono WAV via FFmpeg (in a temporary file), runs whisper-cli.exe,
    writes a .txt transcript (and optional .srt subtitles), and optionally copies the text to the clipboard.
.EXAMPLE
    .\Transcribe-Audio.ps1 -InputFile "C:\path\to\meeting.m4a"
    .\Transcribe-Audio.ps1 -InputFile "lecture.mp4" -Language de -Srt -Clipboard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [string]$Language = "auto",

    [string]$OutDir = "",

    [string]$ModelPath = "",

    [string]$WhisperCli = "",

    [int]$Threads = 8,

    [switch]$Srt,

    [switch]$Clipboard
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Refresh PATH in case ffmpeg was installed in a newer session
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found on PATH. Install with: winget install --id Gyan.FFmpeg -e"
}

if ([string]::IsNullOrWhiteSpace($WhisperCli)) {
    $candidates = @(
        (Join-Path $PSScriptRoot "..\whisper\Release\whisper-cli.exe"),
        (Join-Path $PSScriptRoot "whisper\Release\whisper-cli.exe")
    )
    $WhisperCli = ($candidates | Where-Object { Test-Path -LiteralPath <#
.SYNOPSIS
    Transcribes any local audio or video file using whisper.cpp (large-v3-turbo-q5_0) and FFmpeg.
.DESCRIPTION
    Converts the input file to 16 kHz mono WAV via FFmpeg (in a temporary file), runs whisper-cli.exe,
    writes a .txt transcript (and optional .srt subtitles), and optionally copies the text to the clipboard.
.EXAMPLE
    .\Transcribe-Audio.ps1 -InputFile "C:\path\to\meeting.m4a"
    .\Transcribe-Audio.ps1 -InputFile "lecture.mp4" -Language de -Srt -Clipboard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [string]$Language = "auto",

    [string]$OutDir = "",

    [string]$ModelPath = "",

    [string]$WhisperCli = "",

    [int]$Threads = 8,

    [switch]$Srt,

    [switch]$Clipboard
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Refresh PATH in case ffmpeg was installed in a newer session
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found on PATH. Install with: winget install --id Gyan.FFmpeg -e"
}

$whisperCli = Join-Path $PSScriptRoot "whisper\Release\whisper-cli.exe"
if (-not (Test-Path -LiteralPath $whisperCli)) {
    throw "whisper-cli.exe not found at: $whisperCli"
}

if ([string]::IsNullOrWhiteSpace($ModelPath)) {
    $ModelPath = Join-Path $PSScriptRoot "whisper\models\ggml-large-v3-turbo-q5_0.bin"
}
if (-not (Test-Path -LiteralPath $ModelPath)) {
    throw "Whisper model not found at: $ModelPath"
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputItem = Get-Item -LiteralPath $resolvedInput
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = $inputItem.DirectoryName
}
if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputItem.Name)
$outPrefix = Join-Path $OutDir $baseName
$tempWav = Join-Path ([System.IO.Path]::GetTempPath()) ("whisper_" + [Guid]::NewGuid().ToString("N") + ".wav")

try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Host "Converting audio to 16 kHz mono WAV..." -ForegroundColor Cyan
    & ffmpeg -y -hide_banner -loglevel error -i $resolvedInput -ar 16000 -ac 1 -c:a pcm_s16le $tempWav
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg conversion failed with exit code $LASTEXITCODE"
    }

    $argsList = @(
        "-m", $ModelPath,
        "-f", $tempWav,
        "-l", $Language,
        "-t", $Threads.ToString(),
        "-otxt",
        "-of", $outPrefix
    )
    if ($Srt) {
        $argsList += "-osrt"
    }

    Write-Host "Transcribing with $(Split-Path -Leaf $ModelPath) (lang=$Language, threads=$Threads)..." -ForegroundColor Cyan
    & $whisperCli @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "whisper-cli.exe failed with exit code $LASTEXITCODE"
    }
    $sw.Stop()

    $txtPath = "$outPrefix.txt"
    Write-Host ("Done in {0:N2}s -> {1}" -f $sw.Elapsed.TotalSeconds, $txtPath) -ForegroundColor Green
    if ($Srt) {
        Write-Host ("Subtitles -> {0}.srt" -f $outPrefix) -ForegroundColor Green
    }
    if ($Clipboard -and (Test-Path -LiteralPath $txtPath)) {
        Get-Content -LiteralPath $txtPath -Raw -Encoding UTF8 | Set-Clipboard
        Write-Host "Copied transcript to clipboard." -ForegroundColor Cyan
    }
}
finally {
    if (Test-Path -LiteralPath $tempWav) {
        Remove-Item -LiteralPath $tempWav -Force -ErrorAction SilentlyContinue
    }
}
 } | Select-Object -First 1)
    if (-not $WhisperCli) { $WhisperCli = $candidates[0] }
}
$whisperCli = $WhisperCli
if (-not (Test-Path -LiteralPath $whisperCli)) {
    throw "whisper-cli.exe not found at: $whisperCli"
}

if ([string]::IsNullOrWhiteSpace($ModelPath)) {
    $ModelPath = Join-Path $PSScriptRoot "whisper\models\ggml-large-v3-turbo-q5_0.bin"
}
if (-not (Test-Path -LiteralPath $ModelPath)) {
    throw "Whisper model not found at: $ModelPath"
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputItem = Get-Item -LiteralPath $resolvedInput
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = $inputItem.DirectoryName
}
if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputItem.Name)
$outPrefix = Join-Path $OutDir $baseName
$tempWav = Join-Path ([System.IO.Path]::GetTempPath()) ("whisper_" + [Guid]::NewGuid().ToString("N") + ".wav")

try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Host "Converting audio to 16 kHz mono WAV..." -ForegroundColor Cyan
    & ffmpeg -y -hide_banner -loglevel error -i $resolvedInput -ar 16000 -ac 1 -c:a pcm_s16le $tempWav
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg conversion failed with exit code $LASTEXITCODE"
    }

    $argsList = @(
        "-m", $ModelPath,
        "-f", $tempWav,
        "-l", $Language,
        "-t", $Threads.ToString(),
        "-otxt",
        "-of", $outPrefix
    )
    if ($Srt) {
        $argsList += "-osrt"
    }

    Write-Host "Transcribing with $(Split-Path -Leaf $ModelPath) (lang=$Language, threads=$Threads)..." -ForegroundColor Cyan
    & $whisperCli @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "whisper-cli.exe failed with exit code $LASTEXITCODE"
    }
    $sw.Stop()

    $txtPath = "$outPrefix.txt"
    Write-Host ("Done in {0:N2}s -> {1}" -f $sw.Elapsed.TotalSeconds, $txtPath) -ForegroundColor Green
    if ($Srt) {
        Write-Host ("Subtitles -> {0}.srt" -f $outPrefix) -ForegroundColor Green
    }
    if ($Clipboard -and (Test-Path -LiteralPath $txtPath)) {
        Get-Content -LiteralPath $txtPath -Raw -Encoding UTF8 | Set-Clipboard
        Write-Host "Copied transcript to clipboard." -ForegroundColor Cyan
    }
}
finally {
    if (Test-Path -LiteralPath $tempWav) {
        Remove-Item -LiteralPath $tempWav -Force -ErrorAction SilentlyContinue
    }
}
 } | Select-Object -First 1)
    if (-not $ModelPath) { $ModelPath = $modelCandidates[0] }
}
if (-not (Test-Path -LiteralPath $ModelPath)) {
    throw "Whisper model not found at: $ModelPath"
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputItem = Get-Item -LiteralPath $resolvedInput
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = $inputItem.DirectoryName
}
if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputItem.Name)
$outPrefix = Join-Path $OutDir $baseName
$tempWav = Join-Path ([System.IO.Path]::GetTempPath()) ("whisper_" + [Guid]::NewGuid().ToString("N") + ".wav")

try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Host "Converting audio to 16 kHz mono WAV..." -ForegroundColor Cyan
    & ffmpeg -y -hide_banner -loglevel error -i $resolvedInput -ar 16000 -ac 1 -c:a pcm_s16le $tempWav
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg conversion failed with exit code $LASTEXITCODE"
    }

    $argsList = @(
        "-m", $ModelPath,
        "-f", $tempWav,
        "-l", $Language,
        "-t", $Threads.ToString(),
        "-otxt",
        "-of", $outPrefix
    )
    if ($Srt) {
        $argsList += "-osrt"
    }

    Write-Host "Transcribing with $(Split-Path -Leaf $ModelPath) (lang=$Language, threads=$Threads)..." -ForegroundColor Cyan
    & $whisperCli @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "whisper-cli.exe failed with exit code $LASTEXITCODE"
    }
    $sw.Stop()

    $txtPath = "$outPrefix.txt"
    Write-Host ("Done in {0:N2}s -> {1}" -f $sw.Elapsed.TotalSeconds, $txtPath) -ForegroundColor Green
    if ($Srt) {
        Write-Host ("Subtitles -> {0}.srt" -f $outPrefix) -ForegroundColor Green
    }
    if ($Clipboard -and (Test-Path -LiteralPath $txtPath)) {
        Get-Content -LiteralPath $txtPath -Raw -Encoding UTF8 | Set-Clipboard
        Write-Host "Copied transcript to clipboard." -ForegroundColor Cyan
    }
}
finally {
    if (Test-Path -LiteralPath $tempWav) {
        Remove-Item -LiteralPath $tempWav -Force -ErrorAction SilentlyContinue
    }
}
 } | Select-Object -First 1)
    if (-not $WhisperCli) { $WhisperCli = $candidates[0] }
}
$whisperCli = $WhisperCli
if (-not (Test-Path -LiteralPath $whisperCli)) {
    throw "whisper-cli.exe not found at: $whisperCli"
}

if ([string]::IsNullOrWhiteSpace($ModelPath)) {
        $modelCandidates = @(
        (Join-Path $PSScriptRoot "..\whisper\models\ggml-large-v3-turbo-q5_0.bin"),
        (Join-Path $PSScriptRoot "whisper\models\ggml-large-v3-turbo-q5_0.bin")
    )
    $ModelPath = ($modelCandidates | Where-Object { Test-Path -LiteralPath <#
.SYNOPSIS
    Transcribes any local audio or video file using whisper.cpp (large-v3-turbo-q5_0) and FFmpeg.
.DESCRIPTION
    Converts the input file to 16 kHz mono WAV via FFmpeg (in a temporary file), runs whisper-cli.exe,
    writes a .txt transcript (and optional .srt subtitles), and optionally copies the text to the clipboard.
.EXAMPLE
    .\Transcribe-Audio.ps1 -InputFile "C:\path\to\meeting.m4a"
    .\Transcribe-Audio.ps1 -InputFile "lecture.mp4" -Language de -Srt -Clipboard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [string]$Language = "auto",

    [string]$OutDir = "",

    [string]$ModelPath = "",

    [string]$WhisperCli = "",

    [int]$Threads = 8,

    [switch]$Srt,

    [switch]$Clipboard
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Refresh PATH in case ffmpeg was installed in a newer session
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found on PATH. Install with: winget install --id Gyan.FFmpeg -e"
}

if ([string]::IsNullOrWhiteSpace($WhisperCli)) {
    $candidates = @(
        (Join-Path $PSScriptRoot "..\whisper\Release\whisper-cli.exe"),
        (Join-Path $PSScriptRoot "whisper\Release\whisper-cli.exe")
    )
    $WhisperCli = ($candidates | Where-Object { Test-Path -LiteralPath <#
.SYNOPSIS
    Transcribes any local audio or video file using whisper.cpp (large-v3-turbo-q5_0) and FFmpeg.
.DESCRIPTION
    Converts the input file to 16 kHz mono WAV via FFmpeg (in a temporary file), runs whisper-cli.exe,
    writes a .txt transcript (and optional .srt subtitles), and optionally copies the text to the clipboard.
.EXAMPLE
    .\Transcribe-Audio.ps1 -InputFile "C:\path\to\meeting.m4a"
    .\Transcribe-Audio.ps1 -InputFile "lecture.mp4" -Language de -Srt -Clipboard
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [string]$InputFile,

    [string]$Language = "auto",

    [string]$OutDir = "",

    [string]$ModelPath = "",

    [string]$WhisperCli = "",

    [int]$Threads = 8,

    [switch]$Srt,

    [switch]$Clipboard
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# Refresh PATH in case ffmpeg was installed in a newer session
if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path", "User")
}

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    throw "ffmpeg not found on PATH. Install with: winget install --id Gyan.FFmpeg -e"
}

$whisperCli = Join-Path $PSScriptRoot "whisper\Release\whisper-cli.exe"
if (-not (Test-Path -LiteralPath $whisperCli)) {
    throw "whisper-cli.exe not found at: $whisperCli"
}

if ([string]::IsNullOrWhiteSpace($ModelPath)) {
    $ModelPath = Join-Path $PSScriptRoot "whisper\models\ggml-large-v3-turbo-q5_0.bin"
}
if (-not (Test-Path -LiteralPath $ModelPath)) {
    throw "Whisper model not found at: $ModelPath"
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputItem = Get-Item -LiteralPath $resolvedInput
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = $inputItem.DirectoryName
}
if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputItem.Name)
$outPrefix = Join-Path $OutDir $baseName
$tempWav = Join-Path ([System.IO.Path]::GetTempPath()) ("whisper_" + [Guid]::NewGuid().ToString("N") + ".wav")

try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Host "Converting audio to 16 kHz mono WAV..." -ForegroundColor Cyan
    & ffmpeg -y -hide_banner -loglevel error -i $resolvedInput -ar 16000 -ac 1 -c:a pcm_s16le $tempWav
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg conversion failed with exit code $LASTEXITCODE"
    }

    $argsList = @(
        "-m", $ModelPath,
        "-f", $tempWav,
        "-l", $Language,
        "-t", $Threads.ToString(),
        "-otxt",
        "-of", $outPrefix
    )
    if ($Srt) {
        $argsList += "-osrt"
    }

    Write-Host "Transcribing with $(Split-Path -Leaf $ModelPath) (lang=$Language, threads=$Threads)..." -ForegroundColor Cyan
    & $whisperCli @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "whisper-cli.exe failed with exit code $LASTEXITCODE"
    }
    $sw.Stop()

    $txtPath = "$outPrefix.txt"
    Write-Host ("Done in {0:N2}s -> {1}" -f $sw.Elapsed.TotalSeconds, $txtPath) -ForegroundColor Green
    if ($Srt) {
        Write-Host ("Subtitles -> {0}.srt" -f $outPrefix) -ForegroundColor Green
    }
    if ($Clipboard -and (Test-Path -LiteralPath $txtPath)) {
        Get-Content -LiteralPath $txtPath -Raw -Encoding UTF8 | Set-Clipboard
        Write-Host "Copied transcript to clipboard." -ForegroundColor Cyan
    }
}
finally {
    if (Test-Path -LiteralPath $tempWav) {
        Remove-Item -LiteralPath $tempWav -Force -ErrorAction SilentlyContinue
    }
}
 } | Select-Object -First 1)
    if (-not $WhisperCli) { $WhisperCli = $candidates[0] }
}
$whisperCli = $WhisperCli
if (-not (Test-Path -LiteralPath $whisperCli)) {
    throw "whisper-cli.exe not found at: $whisperCli"
}

if ([string]::IsNullOrWhiteSpace($ModelPath)) {
    $ModelPath = Join-Path $PSScriptRoot "whisper\models\ggml-large-v3-turbo-q5_0.bin"
}
if (-not (Test-Path -LiteralPath $ModelPath)) {
    throw "Whisper model not found at: $ModelPath"
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputItem = Get-Item -LiteralPath $resolvedInput
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = $inputItem.DirectoryName
}
if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputItem.Name)
$outPrefix = Join-Path $OutDir $baseName
$tempWav = Join-Path ([System.IO.Path]::GetTempPath()) ("whisper_" + [Guid]::NewGuid().ToString("N") + ".wav")

try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Host "Converting audio to 16 kHz mono WAV..." -ForegroundColor Cyan
    & ffmpeg -y -hide_banner -loglevel error -i $resolvedInput -ar 16000 -ac 1 -c:a pcm_s16le $tempWav
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg conversion failed with exit code $LASTEXITCODE"
    }

    $argsList = @(
        "-m", $ModelPath,
        "-f", $tempWav,
        "-l", $Language,
        "-t", $Threads.ToString(),
        "-otxt",
        "-of", $outPrefix
    )
    if ($Srt) {
        $argsList += "-osrt"
    }

    Write-Host "Transcribing with $(Split-Path -Leaf $ModelPath) (lang=$Language, threads=$Threads)..." -ForegroundColor Cyan
    & $whisperCli @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "whisper-cli.exe failed with exit code $LASTEXITCODE"
    }
    $sw.Stop()

    $txtPath = "$outPrefix.txt"
    Write-Host ("Done in {0:N2}s -> {1}" -f $sw.Elapsed.TotalSeconds, $txtPath) -ForegroundColor Green
    if ($Srt) {
        Write-Host ("Subtitles -> {0}.srt" -f $outPrefix) -ForegroundColor Green
    }
    if ($Clipboard -and (Test-Path -LiteralPath $txtPath)) {
        Get-Content -LiteralPath $txtPath -Raw -Encoding UTF8 | Set-Clipboard
        Write-Host "Copied transcript to clipboard." -ForegroundColor Cyan
    }
}
finally {
    if (Test-Path -LiteralPath $tempWav) {
        Remove-Item -LiteralPath $tempWav -Force -ErrorAction SilentlyContinue
    }
}
 } | Select-Object -First 1)
    if (-not $ModelPath) { $ModelPath = $modelCandidates[0] }
}
if (-not (Test-Path -LiteralPath $ModelPath)) {
    throw "Whisper model not found at: $ModelPath"
}

$resolvedInput = (Resolve-Path -LiteralPath $InputFile).Path
$inputItem = Get-Item -LiteralPath $resolvedInput
if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = $inputItem.DirectoryName
}
if (-not (Test-Path -LiteralPath $OutDir)) {
    New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
}

$baseName = [System.IO.Path]::GetFileNameWithoutExtension($inputItem.Name)
$outPrefix = Join-Path $OutDir $baseName
$tempWav = Join-Path ([System.IO.Path]::GetTempPath()) ("whisper_" + [Guid]::NewGuid().ToString("N") + ".wav")

try {
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Host "Converting audio to 16 kHz mono WAV..." -ForegroundColor Cyan
    & ffmpeg -y -hide_banner -loglevel error -i $resolvedInput -ar 16000 -ac 1 -c:a pcm_s16le $tempWav
    if ($LASTEXITCODE -ne 0) {
        throw "ffmpeg conversion failed with exit code $LASTEXITCODE"
    }

    $argsList = @(
        "-m", $ModelPath,
        "-f", $tempWav,
        "-l", $Language,
        "-t", $Threads.ToString(),
        "-otxt",
        "-of", $outPrefix
    )
    if ($Srt) {
        $argsList += "-osrt"
    }

    Write-Host "Transcribing with $(Split-Path -Leaf $ModelPath) (lang=$Language, threads=$Threads)..." -ForegroundColor Cyan
    & $whisperCli @argsList
    if ($LASTEXITCODE -ne 0) {
        throw "whisper-cli.exe failed with exit code $LASTEXITCODE"
    }
    $sw.Stop()

    $txtPath = "$outPrefix.txt"
    Write-Host ("Done in {0:N2}s -> {1}" -f $sw.Elapsed.TotalSeconds, $txtPath) -ForegroundColor Green
    if ($Srt) {
        Write-Host ("Subtitles -> {0}.srt" -f $outPrefix) -ForegroundColor Green
    }
    if ($Clipboard -and (Test-Path -LiteralPath $txtPath)) {
        Get-Content -LiteralPath $txtPath -Raw -Encoding UTF8 | Set-Clipboard
        Write-Host "Copied transcript to clipboard." -ForegroundColor Cyan
    }
}
finally {
    if (Test-Path -LiteralPath $tempWav) {
        Remove-Item -LiteralPath $tempWav -Force -ErrorAction SilentlyContinue
    }
}
