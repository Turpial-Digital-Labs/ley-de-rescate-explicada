# Verificación del gate F0 (solo lectura). Uso: pwsh scripts/check-f0.ps1
# Sale con código 1 si algún criterio falla.
$ErrorActionPreference = 'Stop'
Set-Location (Join-Path $PSScriptRoot '..')
$fallas = 0
function Revisar([string]$id, [bool]$ok, [string]$detalle) {
  $marca = if ($ok) { 'OK  ' } else { 'FALLA'; $script:fallas++ }
  Write-Output ("[{0}] {1} - {2}" -f $marca, $id, $detalle)
}

# RF-F0-01 licencias
Revisar 'RF-F0-01' ((Test-Path LICENSE) -and (Select-String -Path LICENSE -Pattern 'MIT License' -Quiet)) 'LICENSE es MIT'
Revisar 'RF-F0-01' ((Test-Path LICENSE-CONTENT) -and (Select-String -Path LICENSE-CONTENT -Pattern 'Attribution 4.0 International' -Quiet)) 'LICENSE-CONTENT es CC BY 4.0'

# RF-F0-02 CLAUDE.md
Revisar 'RF-F0-02' ((Test-Path CLAUDE.md) -and (Select-String -Path CLAUDE.md -Pattern 'Protocolo de cada fase' -Quiet)) 'CLAUDE.md con protocolo'

# RF-F0-03 agentes
$agentes = 'analista-requerimientos','contradictor','revisor-codigo','verificador-calidad','auditor-contenido'
foreach ($a in $agentes) {
  $f = ".claude/agents/$a.md"
  $ok = (Test-Path $f) -and ((Get-Content $f -Raw) -match "(?s)^---\s*\nname:\s*$a\s*\ndescription:\s*\S.+?\ntools:\s*\S.+?\n---")
  Revisar 'RF-F0-03' $ok "agente $a con frontmatter name/description/tools"
}

# RF-F0-04 requisitos: cada fila RF-/RNF- con >= 6 columnas
foreach ($f in 'docs/requerimientos/RF.md','docs/requerimientos/RNF.md') {
  $filas = Select-String -Path $f -Pattern '^\| (RF|RNF)-' | ForEach-Object { $_.Line }
  $cortas = @($filas | Where-Object { ($_.Split('|').Count - 2) -lt 5 })
  Revisar 'RF-F0-04' (($filas.Count -gt 0) -and ($cortas.Count -eq 0)) "$f : $($filas.Count) requisitos, $($cortas.Count) con columnas faltantes"
}
$rf = (Select-String -Path docs/requerimientos/RF.md -Pattern '^\| RF-\d\d ' ).Count
$rnf = (Select-String -Path docs/requerimientos/RNF.md -Pattern '^\| RNF-\d\d ' ).Count
Revisar 'RF-F0-04' (($rf -ge 22) -and ($rnf -ge 14)) "RF-01..22+ ($rf) y RNF-01..14+ ($rnf)"
Revisar 'RF-F0-04' (Test-Path docs/requerimientos/matriz-trazabilidad.md) 'matriz de trazabilidad'

# RF-F0-05 hechos
Revisar 'RF-F0-05' (Test-Path docs/verificacion/F0-hechos-de-partida.md) 'verificación de hechos de partida'
Revisar 'RF-F0-05' (Test-Path docs/verificacion/F0-fuentes-votaciones.md) 'inventario de fuentes de votaciones'

# RF-F0-06 inventario
$inv = @(Get-ChildItem docs/dependencias -Filter 'inventario*.md' -ErrorAction SilentlyContinue)
Revisar 'RF-F0-06' ($inv.Count -ge 2) "$($inv.Count) archivos de inventario"
foreach ($i in $inv) { Revisar 'RF-F0-06' (Select-String -Path $i.FullName -Pattern '2026-12-1\d' -Quiet) "$($i.Name) tiene fecha de consulta" }

# RF-F0-07 ADR
$adrs = @(Get-ChildItem docs/adr -Filter '0*.md' | Where-Object Name -ne '0000-plantilla.md')
Revisar 'RF-F0-07' ($adrs.Count -ge 5) "$($adrs.Count) ADR (mínimo 5)"
foreach ($a in $adrs) {
  $t = Get-Content $a.FullName -Raw
  Revisar 'RF-F0-07' (($t -match '## Objeción del contradictor\s*\n\s*\S') -and ($t -match '## Respuesta\s*\n\s*\S')) "$($a.Name) con objeción y respuesta"
  Revisar 'RF-F0-07' ($t -notmatch '(?i)decisi[oó]n reabierta') "$($a.Name) sin 'decisión reabierta'"
}
$evid = @(Get-ChildItem docs/gates/evidencia/F0 -File -ErrorAction SilentlyContinue)
Revisar 'RF-F0-11' ($evid.Count -ge 5) "evidencia ejecutada archivada en docs/gates/evidencia/F0 ($($evid.Count) archivos)"

# RF-F0-08 plan
Revisar 'RF-F0-08' (Test-Path docs/plan/F1-F2.md) 'plan F1-F2'

# RF-F0-09 comunidad
foreach ($f in 'README.md','CONTRIBUTING.md','CODE_OF_CONDUCT.md','SECURITY.md','CHANGELOG.md','docs/AVISO-LEGAL.md','docs/METODOLOGIA.md','docs/POLITICA-EDITORIAL.md') {
  Revisar 'RF-F0-09' (Test-Path $f) $f
}
foreach ($f in 'error-contenido','dato-desactualizado','accesibilidad','bug') {
  Revisar 'RF-F0-09' (Test-Path ".github/ISSUE_TEMPLATE/$f.yml") "plantilla $f"
}
$idsRf15 = @(Select-String -Path .github/ISSUE_TEMPLATE/error-contenido.yml -Pattern '^\s*id: (articulo|version|capa)\s*$').Count
Revisar 'RF-15' ($idsRf15 -eq 3) "plantilla de error con articulo/version/capa ($idsRf15 de 3)"
Revisar 'RF-23' (Test-Path .github/ISSUE_TEMPLATE/dato-congresista.yml) 'plantilla dato-congresista (rectificación)'

# I-2 (revisor): lo verificado debe ser lo versionado — falla si hay cambios sin commit en archivos que este script evalúa
$sucios = @(git status --porcelain -- LICENSE LICENSE-CONTENT CLAUDE.md README.md CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md CHANGELOG.md .claude/agents docs .github scripts ':!docs/gates/evidencia')
Revisar 'GATE' ($sucios.Count -eq 0) "árbol de trabajo = HEAD en archivos evaluados ($($sucios.Count) cambios sin commit)"

# RF-F0-10 sin código de producto versionado (pipeline/ del autor existe en disco, entra en F1 — ADR-0003)
$versionados = @(git ls-files) + @(git diff --cached --name-only)
$prohibidos = @('apps/','packages/','src/','pipeline/','package.json') | Where-Object { $p = $_; $versionados | Where-Object { $_ -eq $p -or $_.StartsWith($p) } }
Revisar 'RF-F0-10' ($prohibidos.Count -eq 0) ("sin código de producto" + $(if ($prohibidos) { ": encontrado $($prohibidos -join ', ')" } else { '' }))

Write-Output ''
Write-Output ("Resultado: {0} falla(s)" -f $fallas)
exit [int]($fallas -gt 0)
