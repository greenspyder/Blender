# Windows: powershell -ExecutionPolicy Bypass -File tools\run_all.ps1 -Godot "C:\caminho\Godot_v4.7.2-stable_win64_console.exe" [-Configs C_F2_v2,C_F2_v3]
param([string]$Godot = "godot", [string[]]$Configs = @())
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$ver = & $Godot --version
if ($ver -notmatch "^4\.7") { throw "Precisa Godot 4.7.x (achei: $ver)" }
New-Item -ItemType Directory -Force results\godot | Out-Null
$cfg = Get-Content config\configs.json -Raw | ConvertFrom-Json
if ($Configs.Count -eq 0) { $Configs = $cfg.configs.PSObject.Properties.Name }
foreach ($c in $Configs) {
  foreach ($r in 30, 60, 120) {
    & $Godot --headless --path . --fixed-fps $r -- "--config=$c" "--rate=$r" --scale=1 --out=results/godot
    if ($LASTEXITCODE -ne 0) { throw "falhou $c r$r" }
  }
}
foreach ($c in $cfg.cost_scaling.configs) {
  if ($Configs -notcontains $c) { continue }
  foreach ($s in 2, 4, 8) {
    & $Godot --headless --path . --fixed-fps 60 -- "--config=$c" --rate=60 "--scale=$s" --out=results/godot
    if ($LASTEXITCODE -ne 0) { throw "falhou $c s$s" }
  }
}
python tools\analyze.py results\godot
Write-Host "Veredito: results\godot\summary.md"
