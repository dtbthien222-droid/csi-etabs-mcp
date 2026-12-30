param(
    [switch]$NoPush,
    [string]$CommitMessage = ""
)

$ErrorActionPreference = "Stop"
$srcRoot = "C:\Tools\csi-mcp"
$repoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not (Test-Path $srcRoot)) {
    throw "Source folder not found: $srcRoot"
}

$sourceFiles = @(
    "CsiMcp.csproj",
    "Program.cs",
    "ComMessageFilter.cs",
    "CsiClient.cs",
    "CsiClient.Extended.cs",
    "CsiClient.V2.cs"
)

foreach ($f in $sourceFiles) {
    $src = Join-Path $srcRoot $f
    $dst = Join-Path $repoRoot $f
    if (Test-Path $src) {
        Copy-Item -Path $src -Destination $dst -Force
        Write-Host "COPIED: $f"
    }
}

$testSrc = Join-Path $srcRoot "tests\test_v2_integration.py"
$testDstDir = Join-Path $repoRoot "tests"
if (Test-Path $testSrc) {
    New-Item -ItemType Directory -Force -Path $testDstDir | Out-Null
    Copy-Item -Path $testSrc -Destination (Join-Path $testDstDir "test_v2_integration.py") -Force
    Write-Host "COPIED: tests\test_v2_integration.py"
}

if ($NoPush) {
    Write-Host "[-NoPush] Local sync complete."
    exit 0
}

Set-Location $repoRoot
git add -A
$pending = git status --porcelain
if (-not $pending) {
    Write-Host "No changes to commit. Repository is already up to date."
    exit 0
}

if (-not $CommitMessage) {
    $CommitMessage = "Sync csi-mcp source ($(Get-Date -Format 'yyyy-MM-dd HH:mm'))"
}
git commit -q -m $CommitMessage
git push origin main
Write-Host "Push complete!"
