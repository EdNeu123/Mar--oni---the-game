param()
$ErrorActionPreference = 'Stop'
$root = Join-Path $PSScriptRoot '.tools'
New-Item -ItemType Directory -Path $root -Force | Out-Null
$tools = @(
    @{Name='rojo'; Repo='rojo-rbx/rojo'; Pattern='windows.*x86_64|windows.*x64|x86_64.*windows'},
    @{Name='stylua'; Repo='JohnnyMorganz/StyLua'; Pattern='windows.*x86_64|windows.*x64|x86_64.*windows'},
    @{Name='selene'; Repo='Kampfkarren/selene'; Pattern='windows.*x86_64|windows.*x64|x86_64.*windows|windows\.zip$'},
    @{Name='lune'; Repo='lune-org/lune'; Pattern='windows.*x86_64|windows.*x64|x86_64.*windows'}
)
$failures = @()
foreach ($tool in $tools) {
    try {
        $dest = Join-Path $root $tool.Name
        $installed = Join-Path $dest "$($tool.Name).exe"
        if (Test-Path -LiteralPath $installed -PathType Leaf) {
            & $installed --version
            if ($LASTEXITCODE -ne 0) { throw 'O executável local falhou no teste de versão.' }
            continue
        }
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$($tool.Repo)/releases/latest" -TimeoutSec 20
        $asset = $release.assets | Where-Object { $_.name.EndsWith('.zip') -and $_.name -match $tool.Pattern } | Select-Object -First 1
        if (-not $asset) { throw 'Pacote Windows x64 não encontrado.' }
        New-Item -ItemType Directory -Path $dest -Force | Out-Null
        $archive = Join-Path $dest $asset.name
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $archive -TimeoutSec 50
        $sha = (Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($asset.digest -and $asset.digest -ne "sha256:$sha") { throw 'O hash divergiu dos metadados da release oficial.' }
        Expand-Archive -LiteralPath $archive -DestinationPath $dest -Force
        $exe = Get-ChildItem -LiteralPath $dest -Filter "$($tool.Name).exe" -Recurse -File | Select-Object -First 1
        if (-not $exe) { throw 'Executável não encontrado.' }
        $version = & $exe.FullName --version
        if ($LASTEXITCODE -ne 0) { throw 'O teste de versão falhou.' }
        [pscustomobject]@{Tool=$tool.Name; Version=$version; Distribution=$release.tag_name; VerifiedReleaseDigest=[bool]$asset.digest; Executable=$exe.FullName}
        Remove-Item -LiteralPath $archive
    } catch {
        $failures += "$($tool.Name): $($_.Exception.Message)"
    }
}
if ($failures.Count) { throw ($failures -join [Environment]::NewLine) }
