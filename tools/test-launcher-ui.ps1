$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = [IO.File]::ReadAllText((Join-Path $root 'scripts\DabinLauncher.ps1'))
$tail = @'
function Invoke-LauncherEngine {
  param($PackageRoot,$Action,$ImagePath)
  if ($choose.Enabled -or $check.Enabled -or $restore.Enabled -or $apply.Enabled) { throw 'Controls remain enabled during an operation.' }
  if ($Action -eq 'Apply' -and $ImagePath -ne $script:selectedImage) { throw 'Wrong selected image passed.' }
  if ($script:simulateFailure) { return @{ExitCode=7;Output='无法连接 Codex 调试端口';LogPath='fixture.log'} }
  return @{ExitCode=0;Output='fixture success';LogPath='fixture.log'}
}
$form.Show()
try {
  $script:selectedImage = Join-Path $packageRoot 'assets\default-launcher-background-960x720.png'
  Show-Preview $script:selectedImage
  Set-ApplyEnabled $true
  $apply.PerformClick()
  if ($status.Text -notmatch '^已应用' -or -not $apply.Enabled -or -not $choose.Enabled) { throw 'Success state did not recover.' }
  $script:simulateFailure = $true
  $apply.PerformClick()
  if ($status.Text -notmatch '无法连接 Codex 调试端口' -or -not $restore.Enabled -or -not $apply.Enabled) { throw 'Failure state did not recover.' }
  Write-Output 'PASS: actual WinForms click handlers, busy controls, selected image forwarding, success/failure states.'
} finally { $form.Close();$form.Dispose() }
'@
$pattern = '(?s)if \(\$SelfTest\) \{.*?\n\} else \{\s*\[void\]\$form\.ShowDialog\(\)\s*\}\s*\$form\.Dispose\(\)'
$source = [regex]::Replace($source,$pattern,$tail,1)
$source = $source.Replace('$scriptRoot = $PSScriptRoot', '$scriptRoot = ' + "'" + (Join-Path $root 'scripts').Replace("'","''") + "'")
& ([scriptblock]::Create($source))
