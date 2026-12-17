$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$buildDir = Join-Path $root 'build'
$pythonInstaller = Join-Path $buildDir 'python-3.12.10-amd64.exe'
$pythonUrl = 'https://www.python.org/ftp/python/3.12.10/python-3.12.10-amd64.exe'
$expectedHash = '67b5635e80ea51072b87941312d00ec8927c4db9ba18938f7ad2d27b328b95fb'

New-Item -ItemType Directory -Path $buildDir -Force | Out-Null

if (-not (Test-Path $pythonInstaller)) {
    & curl.exe --fail --location --silent --show-error --output $pythonInstaller $pythonUrl
    if ($LASTEXITCODE -ne 0) {
        throw 'Downloading the official Python installer failed.'
    }
}

$actualHash = (Get-FileHash -Path $pythonInstaller -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actualHash -ne $expectedHash) {
    throw "Python installer SHA256 mismatch. Expected $expectedHash; got $actualHash."
}

$signature = Get-AuthenticodeSignature -FilePath $pythonInstaller
if ($signature.Status -ne 'Valid' -or
    $signature.SignerCertificate.Subject -notlike '*Python Software Foundation*') {
    throw 'The Python installer does not have a valid Python Software Foundation signature.'
}

$isccCandidates = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'),
    (Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe'),
    (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe')
)
$iscc = $isccCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) {
    $command = Get-Command ISCC.exe -ErrorAction SilentlyContinue
    if ($command) {
        $iscc = $command.Source
    }
}
if (-not $iscc) {
    throw 'Inno Setup 6 was not found. Install it, then run this script again.'
}

& $iscc (Join-Path $root 'AirCastSetup.iss')
if ($LASTEXITCODE -ne 0) {
    throw "Inno Setup compilation failed with exit code $LASTEXITCODE."
}

Write-Output "Installer created: $(Join-Path $root 'dist\AirCastSetup.exe')"
