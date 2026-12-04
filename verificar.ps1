$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
foreach ($tool in @('rojo','stylua','selene','lune')) {
    $exe = Join-Path $root ".tools\$tool\$tool.exe"
    & $exe --version
    if ($LASTEXITCODE -ne 0) { throw "Falha ao verificar $tool" }
}
$rojo = Join-Path $root '.tools\rojo\rojo.exe'
$project = Join-Path $root 'default.project.json'
$output = Join-Path $root 'build\MareOni-Base.rbxlx'
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $output) | Out-Null
& $rojo build $project -o $output
if ($LASTEXITCODE -ne 0) { throw 'O build do Rojo falhou.' }
[xml]$model = Get-Content -Raw -LiteralPath $output
if ($model.roblox.Item.Count -lt 4) { throw 'Serviços do projeto incompletos.' }
Write-Output 'Build local e serviços verificados.'
