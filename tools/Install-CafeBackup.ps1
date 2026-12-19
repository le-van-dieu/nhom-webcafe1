# Compile the SQL Server Express backup helper for the current Windows user.
$ErrorActionPreference='Stop'
$name='MocCafe-SQLExpress-Daily'
$folder='E:\CV Ung Dung\MocCafe'
New-Item -ItemType Directory -Path $folder -Force | Out-Null
$exe=Join-Path $folder 'CafeBackup.exe'
$site=(Resolve-Path (Join-Path $PSScriptRoot '..\N9_QLCAFE\N9_QLCAFE')).Path
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe "/out:$exe" /reference:System.Configuration.dll /reference:System.Xml.Linq.dll /reference:System.IO.Compression.dll /reference:System.IO.Compression.FileSystem.dll (Join-Path $PSScriptRoot 'CafeBackup.cs')
if($LASTEXITCODE -ne 0){throw 'Cannot build backup utility'}
$action=New-ScheduledTaskAction -Execute $exe -Argument ('"'+$site+'"')
$trigger=New-ScheduledTaskTrigger -Daily -At '22:30'
$who=New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
$settings=New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
$existing=Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue
if($existing -and $existing.Description -ne 'Moc Cafe SQL Express backup with checksum and verification'){throw 'Task name already taken'}
Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Principal $who -Settings $settings -Description 'Moc Cafe SQL Express backup with checksum and verification' -Force | Out-Null
Get-ScheduledTask -TaskName $name | Select-Object TaskName,State
