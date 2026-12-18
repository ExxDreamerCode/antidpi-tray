#requires -Version 5.1
$ErrorActionPreference = 'Stop'
$root   = $PSScriptRoot
$user   = "$env:USERDOMAIN\$env:USERNAME"

Write-Host '=== AntiDPI: scheduled tasks setup ==='
Write-Host ''

function New-TrayTask([string]$Name, [string]$Script) {
    $existing = Get-ScheduledTask -TaskName $Name -ErrorAction SilentlyContinue
    if($existing){ Unregister-ScheduledTask -TaskName $Name -Confirm:$false }

    $action = New-ScheduledTaskAction -Execute 'powershell.exe' `
        -Argument ('-NoLogo -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "{0}"' -f $Script) `
        -WorkingDirectory $root
    $principal = New-ScheduledTaskPrincipal -UserId $user -LogonType S4U -RunLevel Highest
    $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries `
        -ExecutionTimeLimit ([TimeSpan]::Zero) -MultipleInstances IgnoreNew

    Register-ScheduledTask -TaskName $Name -Action $action -Principal $principal -Settings $settings | Out-Null
    Write-Host ("[OK] Task created: {0}" -f $Name) -ForegroundColor Green
}

for($n=1; $n -le 10; $n++){
    $old = "AntiDPI Start $n"
    if(Get-ScheduledTask -TaskName $old -ErrorAction SilentlyContinue){
        Unregister-ScheduledTask -TaskName $old -Confirm:$false
        Write-Host ("[CLEANUP] Removed outdated task: {0}" -f $old) -ForegroundColor DarkGray
    }
}

# remove all legacy / previous-named tasks before creating fresh ones
foreach ($old in @('Igareck AntiDPI Start','Igareck AntiDPI Stop','AntiDPI Stop','AntiDPI Start')) {
    if(Get-ScheduledTask -TaskName $old -ErrorAction SilentlyContinue){
        Unregister-ScheduledTask -TaskName $old -Confirm:$false
        Write-Host ("[CLEANUP] Removed outdated task: {0}" -f $old) -ForegroundColor DarkGray
    }
}

New-TrayTask -Name 'AntiDPI Stop'  -Script "$root\Stop-AntiDPI.ps1"
New-TrayTask -Name 'AntiDPI Start' -Script "$root\Start-Strategy.ps1"

Write-Host ''
Write-Host 'Verification (launching strategy 4 via scheduler)...'
$cmdPath = Join-Path $root '_state\tray_cmd.json'
@{ Profile = 4 } | ConvertTo-Json | Set-Content -LiteralPath $cmdPath -Encoding UTF8

schtasks /run /tn 'AntiDPI Stop' | Out-Null
Start-Sleep -Seconds 2
schtasks /run /tn 'AntiDPI Start' | Out-Null

$ok = $false
for($i=0; $i -lt 20; $i++){
    Start-Sleep -Seconds 1
    if(Get-Process -Name 'winws2' -ErrorAction SilentlyContinue){ $ok = $true; break }
}

if($ok){
    Write-Host '[OK] winws2 started via scheduled task. No UAC required.' -ForegroundColor Green
    Write-Host 'Stopping back...'
    schtasks /run /tn 'AntiDPI Stop' | Out-Null
    Start-Sleep -Seconds 3
    if(Get-Process -Name 'winws2' -ErrorAction SilentlyContinue){
        Write-Host '[WARNING] winws2 did not stop - check logs in $root\..\logs' -ForegroundColor Yellow
    }else{
        Write-Host '[OK] Stop works too.' -ForegroundColor Green
    }
    Write-Host ''
    Write-Host 'Done! Tray on/off and strategy switching now works without UAC.' -ForegroundColor Green
    Start-Sleep -Seconds 8
}else{
    Write-Host '[ERROR] winws2 did not start within 20 seconds.' -ForegroundColor Red
    Write-Host 'Check the log in $root\..\logs' -ForegroundColor Red
    Read-Host 'Press Enter to close'
}
