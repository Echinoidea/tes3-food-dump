
# export-ingredients.ps1
# Script to export all ingredient records from Morrowind ESM/ESP files

# ============================================
# CONFIGURATION - Edit these paths for your setup
# ============================================

# Path to your SiltStrider Game Root folder (contains Morrowind.esm, Tribunal.esm, Bloodmoon.esm)
$gameRootPath = "C:\\Modding\\SiltStrider\\Game Root"

# Path to your SiltStrider mods folder
$modsPath = "C:\\Modding\\SiltStrider\\mods"

# Path to tes3cmd executable
$tes3cmdPath = "C:\\Users\\gabri\\Downloads\\tes3cmd.exe"

# Output file path (where to save the ingredient list)
$outputFile = "ingredients-all.txt"

# ============================================
# SCRIPT - Don't edit below unless you know what you're doing
# ============================================

Write-Host "Morrowind Ingredient Exporter" -ForegroundColor Cyan
Write-Host "==============================" -ForegroundColor Cyan
Write-Host ""

# Validate paths exist
if (-not (Test-Path $gameRootPath)) {
    Write-Host "ERROR: Game Root path not found: $gameRootPath" -ForegroundColor Red
    Write-Host "Please edit the script and set the correct path for `$gameRootPath" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $modsPath)) {
    Write-Host "ERROR: Mods path not found: $modsPath" -ForegroundColor Red
    Write-Host "Please edit the script and set the correct path for `$modsPath" -ForegroundColor Yellow
    exit 1
}

if (-not (Test-Path $tes3cmdPath)) {
    Write-Host "ERROR: tes3cmd not found: $tes3cmdPath" -ForegroundColor Red
    Write-Host "Please edit the script and set the correct path for `$tes3cmdPath" -ForegroundColor Yellow
    Write-Host "Download tes3cmd from: https://github.com/john-moonsugar/tes3cmd" -ForegroundColor Yellow
    exit 1
}

Write-Host "Searching for ESM/ESP files..." -ForegroundColor Green
Write-Host "  Game Root: $gameRootPath" -ForegroundColor Gray
Write-Host "  Mods: $modsPath" -ForegroundColor Gray
Write-Host ""

# Get all .esm and .esp files
$gameRootFiles = Get-ChildItem -Path $gameRootPath -Include "*.esm","*.esp","*.ESP" -File
$modsFiles = Get-ChildItem -Path $modsPath -Include "*.esm","*.esp","*.ESP" -Recurse -Depth 2

Write-Host "Found $($gameRootFiles.Count) files in Game Root" -ForegroundColor Green
Write-Host "Found $($modsFiles.Count) files in Mods folder" -ForegroundColor Green
Write-Host ""

# Combine all files
$allFiles = ($gameRootFiles + $modsFiles) | Select-Object -ExpandProperty FullName

if ($allFiles.Count -eq 0) {
    Write-Host "ERROR: No ESM/ESP files found!" -ForegroundColor Red
    exit 1
}

Write-Host "Total files to process: $($allFiles.Count)" -ForegroundColor Cyan
Write-Host ""
Write-Host "Running tes3cmd to extract ingredients..." -ForegroundColor Green

# Run tes3cmd
try {
    & $tes3cmdPath dump --type INGR $allFiles > $outputFile
    
    if (Test-Path $outputFile) {
        $lineCount = (Get-Content $outputFile).Count
        Write-Host ""
        Write-Host "SUCCESS!" -ForegroundColor Green
        Write-Host "Exported $lineCount ingredient records to: $outputFile" -ForegroundColor Cyan
    } else {
        Write-Host "ERROR: Output file was not created" -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "ERROR running tes3cmd: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Done!" -ForegroundColor Green