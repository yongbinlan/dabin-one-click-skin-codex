$ErrorActionPreference = 'Stop'
. (Join-Path (Split-Path -Parent $PSScriptRoot) 'scripts\LauncherEngine.ps1')
$fixture = Join-Path ([IO.Path]::GetTempPath()) ('skin-launcher-test-' + [guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory((Join-Path $fixture 'scripts'))
$entry = Join-Path $fixture 'scripts\dabin-skin.ps1'
$sample = @'
param([string]$Action,[string]$ImagePath)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
if ($Action -eq 'Check') { [Console]::Error.WriteLine('无法连接 Codex 调试端口'); exit 7 }
[Console]::Out.WriteLine($ImagePath)
exit 0
'@
[IO.File]::WriteAllText($entry, $sample, [Text.UTF8Encoding]::new($true))
$image = Join-Path $fixture '图片 空格 & name.png'
$ok = Invoke-LauncherEngine -PackageRoot $fixture -Action Apply -ImagePath $image
if ($ok.ExitCode -ne 0 -or $ok.Output -ne $image) { throw '成功退出码或中文路径传递错误。' }
$failed = Invoke-LauncherEngine -PackageRoot $fixture -Action Check
if ($failed.ExitCode -ne 7 -or $failed.Output -notmatch '无法连接 Codex 调试端口') { throw '失败退出码或中文错误解码错误。' }
if ((Get-Content -LiteralPath $failed.LogPath -Raw -Encoding UTF8) -notmatch '无法连接 Codex 调试端口') { throw '完整日志没有保留 stderr。' }
Write-Output 'PASS: successful exit, quoted Unicode image path, failed exit, UTF8 error, persistent combined log.'
