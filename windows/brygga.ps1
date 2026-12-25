# XHU Brygga för Windows – andra halvan av xhu gaming OS Windows-bryggan.
#  -Install    installerar (körs av "Installera XHU Brygga.cmd" som administratör)
#  -Uninstall  tar bort allt
#  -ReadEsp    (vid inloggning, som admin) läser lappen från xhu gaming OS på EFI-partitionen
#  -Launch     (vid inloggning, som du) startar spelet från lappen
#  -ToLinux    (genvägen på skrivbordet) startar om direkt till xhu gaming OS
param([switch]$Install, [switch]$Uninstall, [switch]$ReadEsp, [switch]$Launch, [switch]$ToLinux)
$ErrorActionPreference = 'Stop'
$Dir = Join-Path $env:ProgramData 'XHU\Brygga'
$Cfg = Join-Path $Dir 'config.json'
$Pending = Join-Path $Dir 'pending.json'
$Log = Join-Path $Dir 'brygga.log'
$TaskEsp = 'XHU Brygga ESP'
$TaskLinux = 'XHU Brygga till xhu'
function Log($m) { try { Add-Content -Path $Log -Value ("{0:yyyy-MM-dd HH:mm:ss} {1}" -f (Get-Date), $m) -Encoding UTF8 } catch {} }

function Find-LinuxEntry {
  # bcdedit skriver på Windows-språket, så vi letar efter GUID + ett Linux-namn i varje block
  $txt = (& bcdedit /enum firmware) -join "`n"
  $blocks = $txt -split "`n-{5,}`n|`n`n"
  $hits = @()
  foreach ($b in $blocks) {
    $g = [regex]::Match($b, '\{[0-9a-fA-F-]{36}\}')
    if ($g.Success -and $b -match '(?i)fedora|bazzite|xhu|grub|shim|linux') {
      $name = ($b -split "`n" | Where-Object { $_ -match '(?i)fedora|bazzite|xhu|grub|shim|linux' } | Select-Object -First 1).Trim()
      $hits += [pscustomobject]@{ Guid = $g.Value; Name = $name }
    }
  }
  return $hits
}

function Mount-Esp {
  $used = (Get-PSDrive -PSProvider FileSystem).Name
  $letter = [char[]](90..77) | Where-Object { $used -notcontains [string]$_ } | Select-Object -First 1
  if (-not $letter) { throw 'Ingen ledig enhetsbokstav' }
  & mountvol "$($letter):" /S | Out-Null
  return "$($letter):"
}

if ($Install) {
  Write-Host ''
  Write-Host '  XHU BRYGGA  -  Windows-halvan av xhu gaming OS' -ForegroundColor Green
  Write-Host ''
  New-Item -ItemType Directory -Force -Path $Dir | Out-Null
  Copy-Item -Force (Join-Path $PSScriptRoot 'brygga.ps1') $Dir
  Copy-Item -Force (Join-Path $PSScriptRoot 'xhu.ico') $Dir
  $hits = @(Find-LinuxEntry)
  if ($hits.Count -eq 0) {
    Write-Host '  Hittade inte xhu gaming OS i datorns startlista (UEFI).' -ForegroundColor Yellow
    Write-Host '  Spel-starten fungerar ändå, men genvägen tillbaka till xhu kan inte skapas.'
    $guid = $null
  } elseif ($hits.Count -eq 1) {
    $guid = $hits[0].Guid; Write-Host "  Hittade xhu gaming OS: $($hits[0].Name)"
  } else {
    Write-Host '  Flera Linux-poster hittades:'
    for ($i = 0; $i -lt $hits.Count; $i++) { Write-Host "   [$($i + 1)] $($hits[$i].Name)  $($hits[$i].Guid)" }
    $n = [int](Read-Host '  Vilken är xhu gaming OS? Skriv siffran')
    $guid = $hits[[math]::Max(0, $n - 1)].Guid
  }
  @{ linuxGuid = $guid } | ConvertTo-Json | Set-Content -Path $Cfg -Encoding UTF8
  $ps = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
  $script = Join-Path $Dir 'brygga.ps1'
  $user = "$env:USERDOMAIN\$env:USERNAME"
  $p = New-ScheduledTaskPrincipal -UserId $user -LogonType Interactive -RunLevel Highest
  $set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 5)
  $a1 = New-ScheduledTaskAction -Execute $ps -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`" -ReadEsp"
  Register-ScheduledTask -TaskName $TaskEsp -Action $a1 -Trigger (New-ScheduledTaskTrigger -AtLogOn -User $user) -Principal $p -Settings $set -Force | Out-Null
  $a2 = New-ScheduledTaskAction -Execute $ps -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`" -ToLinux"
  Register-ScheduledTask -TaskName $TaskLinux -Action $a2 -Principal $p -Settings $set -Force | Out-Null
  $sh = New-Object -ComObject WScript.Shell
  $startup = [Environment]::GetFolderPath('Startup')
  $l = $sh.CreateShortcut((Join-Path $startup 'XHU Brygga.lnk'))
  $l.TargetPath = $ps; $l.Arguments = "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`" -Launch"
  $l.WindowStyle = 7; $l.IconLocation = (Join-Path $Dir 'xhu.ico'); $l.Save()
  if ($guid) {
    $d = $sh.CreateShortcut((Join-Path ([Environment]::GetFolderPath('Desktop')) 'Starta om till xhu gaming OS.lnk'))
    $d.TargetPath = "$env:SystemRoot\System32\schtasks.exe"; $d.Arguments = "/run /tn `"$TaskLinux`""
    $d.WindowStyle = 7; $d.IconLocation = (Join-Path $Dir 'xhu.ico'); $d.Description = 'Startar om direkt till xhu gaming OS'; $d.Save()
    Write-Host '  ✔ Ikonen "Starta om till xhu gaming OS" ligger på skrivbordet.' -ForegroundColor Green
  }
  Write-Host '  ✔ Spel som du väljer i xhu gaming OS startar nu av sig själv när Windows har startat.' -ForegroundColor Green
  Write-Host ''
  Log "installerad, linux=$guid"
  exit 0
}

if ($Uninstall) {
  foreach ($t in $TaskEsp, $TaskLinux) { Unregister-ScheduledTask -TaskName $t -Confirm:$false -ErrorAction SilentlyContinue }
  Remove-Item -Force -ErrorAction SilentlyContinue (Join-Path ([Environment]::GetFolderPath('Startup')) 'XHU Brygga.lnk'), (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Starta om till xhu gaming OS.lnk')
  Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $Dir
  Write-Host '  XHU Brygga är borttagen.'
  exit 0
}

if ($ReadEsp) {
  $drive = $null
  try {
    $drive = Mount-Esp
    $f = Join-Path $drive 'xhu\launch.json'
    if (Test-Path $f) { Copy-Item -Force $f $Pending; Remove-Item -Force $f; Log "lapp hittad: $(Get-Content $Pending -Raw)" }
  } catch { Log "ReadEsp: $_" } finally { if ($drive) { & mountvol $drive /D | Out-Null } }
  exit 0
}

if ($Launch) {
  $state = Join-Path $env:LOCALAPPDATA 'XHU\brygga-last.txt'
  New-Item -ItemType Directory -Force -Path (Split-Path $state) | Out-Null
  $last = 0; if (Test-Path $state) { $last = [int64]((Get-Content $state -Raw).Trim()) }
  for ($i = 0; $i -lt 60; $i++) {
    if (Test-Path $Pending) {
      try {
        $j = Get-Content $Pending -Raw -Encoding UTF8 | ConvertFrom-Json
        $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
        if ([int64]$j.at -gt $last) {
          Set-Content -Path $state -Value $j.at
          # bara Steam-spel, och bara om lappen är färsk (högst 30 min gammal)
          if ($j.url -match '^steam://rungameid/\d{1,10}$' -and ($now - [int64]$j.at) -lt 1800) {
            Log "startar $($j.game) ($($j.url))"
            Start-Sleep -Seconds 4
            Start-Process $j.url
          } else { Log "lappen ignorerad: $($j.url)" }
        }
      } catch { Log "Launch: $_" }
      exit 0
    }
    Start-Sleep -Seconds 2
  }
  exit 0
}

if ($ToLinux) {
  try {
    $c = Get-Content $Cfg -Raw | ConvertFrom-Json
    if (-not $c.linuxGuid) { throw 'xhu gaming OS hittades inte vid installationen' }
    & bcdedit /set '{fwbootmgr}' bootsequence $c.linuxGuid | Out-Null
    Log "startar om till xhu ($($c.linuxGuid))"
    & shutdown /r /t 0
  } catch { Log "ToLinux: $_" }
  exit 0
}
Write-Host 'Kör "Installera XHU Brygga.cmd".'
