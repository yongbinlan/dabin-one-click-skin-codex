param(
  [Parameter(Mandatory=$true)][string]$LegacyRoot,
  [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $LegacyRoot).Path
$patchRoot = Join-Path (Split-Path -Parent $PSScriptRoot) 'compat\legacy-20261203'
$manifest = Get-Content -LiteralPath (Join-Path $patchRoot 'manifest.json') -Raw -Encoding UTF8 | ConvertFrom-Json
$patch = Join-Path $patchRoot 'fix.patch'
$git = (Get-Command git.exe -ErrorAction Stop).Source
$states = @()
foreach ($entry in $manifest.files) {
  $path = [IO.Path]::GetFullPath((Join-Path $root $entry.path))
  if (-not $path.StartsWith($root.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) { throw '补丁路径越界。' }
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { throw "旧版文件缺失：$($entry.path)" }
  if ((Get-Item -LiteralPath $path).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw '不支持链接文件。' }
  $hash = (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash
  if ($hash -eq $entry.afterSha256) { $states += 'after' }
  elseif ($hash -eq $entry.beforeSha256) { $states += 'before' }
  else { throw "文件版本不匹配，未执行覆盖：$($entry.path)。请先按兼容说明人工核对。" }
}
if (@($states | Where-Object { $_ -ne 'after' }).Count -eq 0) { Write-Output '兼容修复已安装；未修改文件。'; exit 0 }
if (@($states | Where-Object { $_ -ne 'before' }).Count -gt 0) { throw '检测到部分修复状态；请核对已有备份，禁止混合覆盖。' }
& $git -C $root apply --check --whitespace=nowarn $patch
if ($LASTEXITCODE -ne 0) { throw '补丁预检未通过；未修改文件。' }
if ($CheckOnly) { Write-Output '版本与补丁预检通过；未修改文件。'; exit 0 }
$backup = Join-Path $root ('logs\legacy-repair-' + (Get-Date -Format 'yyyyMMdd-HHmmss-fff'))
foreach ($entry in $manifest.files) {
  $target = Join-Path $backup $entry.path
  [void][IO.Directory]::CreateDirectory((Split-Path -Parent $target))
  Copy-Item -LiteralPath (Join-Path $root $entry.path) -Destination $target -ErrorAction Stop
}
& $git -C $root apply --whitespace=nowarn $patch
if ($LASTEXITCODE -ne 0) { throw "补丁未完成；原文件备份位于 $backup" }
foreach ($entry in $manifest.files) {
  if ((Get-FileHash -LiteralPath (Join-Path $root $entry.path) -Algorithm SHA256).Hash -ne $entry.afterSha256) {
    throw "结果不符：$($entry.path)；备份位于 $backup"
  }
}
Write-Output "兼容代码已更新。备份：$backup。未重启进程、未删除锁、未应用主题。请按兼容说明完成后台恢复与界面验证。"
