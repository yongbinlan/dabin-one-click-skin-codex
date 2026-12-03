function Invoke-LauncherEngine {
  param(
    [Parameter(Mandatory=$true)][string]$PackageRoot,
    [ValidateSet('Check','Apply','Status','Pause','Restore')][string]$Action,
    [string]$ImagePath
  )
  $logRoot = Join-Path $PackageRoot 'logs'
  [void][IO.Directory]::CreateDirectory($logRoot)
  $stamp = Get-Date -Format 'yyyyMMdd-HHmmss-fff'
  $log = Join-Path $logRoot "$stamp-$Action.log"
  $stderr = Join-Path $logRoot "$stamp-$Action.stderr.log"
  $exe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
  $entry = Join-Path $PackageRoot 'scripts\dabin-skin.ps1'
  $arguments = '-NoProfile -ExecutionPolicy Bypass -File "' + $entry + '" -Action ' + $Action
  if ($ImagePath) { $arguments += ' -ImagePath "' + $ImagePath + '"' }
  $process = $null
  try {
    $process = Start-Process -FilePath $exe -ArgumentList $arguments -WindowStyle Hidden -PassThru -RedirectStandardOutput $log -RedirectStandardError $stderr -ErrorAction Stop
    # Keep the handle alive: PowerShell 5.1 may otherwise return a null ExitCode.
    $null = $process.Handle
    while (-not $process.HasExited) {
      if ('System.Windows.Forms.Application' -as [type]) { [Windows.Forms.Application]::DoEvents() }
      Start-Sleep -Milliseconds 100
      $process.Refresh()
    }
    $process.WaitForExit()
    $exitCode = $process.ExitCode
    if ($null -eq $exitCode) { throw '未能读取换肤进程的退出状态。' }
    $output = Get-Content -LiteralPath $log -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    $errors = Get-Content -LiteralPath $stderr -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if ($errors) { Add-Content -LiteralPath $log -Value $errors -Encoding UTF8 }
    return @{ ExitCode=$exitCode; Output=("$output`n$errors").Trim(); LogPath=$log }
  } catch {
    Add-Content -LiteralPath $log -Value $_.Exception.Message -Encoding UTF8
    return @{ ExitCode=1; Output=$_.Exception.Message; LogPath=$log }
  } finally { if ($process) { $process.Dispose() } }
}
