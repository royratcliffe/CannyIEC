param(
    [string] $CodesysExe = $env:CODESYS_EXE,
    [string] $InstancePath = $env:CODESYS_INSTANCE_PATH
)

$ErrorActionPreference = 'Stop'

if (-not $CodesysExe) {
    $CodesysExe = Join-Path $env:ProgramFiles 'CODESYS 3.5.22.60\CODESYS\Common\CODESYS.exe'
}
if (-not (Test-Path -LiteralPath $CodesysExe -PathType Leaf)) {
    throw "CODESYS executable not found at '$CodesysExe'. Set CODESYS_EXE to the installed executable."
}
$CodesysExe = (Resolve-Path -LiteralPath $CodesysExe).Path

if (-not $InstancePath) {
    $codesysRoot = Split-Path -Parent (Split-Path -Parent $CodesysExe)
    $InstancePath = Join-Path $codesysRoot 'AdditionalFolders\Default'
}
if (-not (Test-Path -LiteralPath $InstancePath -PathType Container)) {
    throw "CODESYS instance not found at '$InstancePath'. Set CODESYS_INSTANCE_PATH to the instance directory."
}
$InstancePath = (Resolve-Path -LiteralPath $InstancePath).Path

$testDir = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) "codesys-test-$([guid]::NewGuid())")
$previousResult = $env:CODESYS_TEST_RESULT
try {
    $env:CODESYS_TEST_RESULT = Join-Path $testDir.FullName 'result.ok'
    $script = Join-Path $PSScriptRoot 'run.py'
    $arguments = @(
        '--noUI'
        '--profile="CODESYS V3.5 SP22 Patch 6"'
        "--additionalfolder=`"$InstancePath`""
        "--runscript=`"$script`""
    )
    $process = Start-Process -FilePath $CodesysExe -ArgumentList $arguments -NoNewWindow -Wait -PassThru

    if ($process.ExitCode -ne 0) {
        throw "CODESYS exited with code $($process.ExitCode)."
    }
    if (-not (Test-Path -LiteralPath $env:CODESYS_TEST_RESULT -PathType Leaf) -or
        (Get-Content -LiteralPath $env:CODESYS_TEST_RESULT -Raw) -cne 'OK') {
        throw 'CODESYS did not confirm that all simulation tests passed.'
    }
    Write-Host 'CODESYS simulation tests passed.'
} finally {
    $env:CODESYS_TEST_RESULT = $previousResult
    Remove-Item -LiteralPath $testDir.FullName -Recurse
}
