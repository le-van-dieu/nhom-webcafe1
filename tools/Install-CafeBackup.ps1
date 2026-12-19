# Compile the local helper for the current Windows user. No PowerShell policy changes needed.
$ErrorActionPreference='Stop'
$name='MocCafe-LocalDB-Daily'
$folder='E:\CV Ung Dung\MocCafe'
New-Item -ItemType Directory -Path $folder -Force | Out-Null
$db=[Data.SqlClient.SqlConnection]::new('Data Source=(localdb)\SQLEXPRESS;Initial Catalog=quanlyquancafe;Integrated Security=True')
try{
    $db.Open()
    $cmd=$db.CreateCommand()
    $cmd.CommandText="SELECT CONVERT(nvarchar(1024),SERVERPROPERTY('ErrorLogFileName'))"
    [IO.File]::WriteAllText((Join-Path $folder 'instance-log.txt'),[string]$cmd.ExecuteScalar())
} finally { $db.Dispose() }
$exe=Join-Path $folder 'CafeBackup.exe'
$site=(Resolve-Path (Join-Path $PSScriptRoot '..\N9_QLCAFE\N9_QLCAFE')).Path
& "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe "/out:$exe" /reference:System.IO.Compression.dll /reference:System.IO.Compression.FileSystem.dll (Join-Path $PSScriptRoot 'CafeBackup.cs')
if($LASTEXITCODE -ne 0){throw 'Cannot build backup utility'}
$action=New-ScheduledTaskAction -Execute $exe -Argument ('"'+$site+'"')
$trigger=New-ScheduledTaskTrigger -Daily -At '22:30'
$who=New-ScheduledTaskPrincipal -UserId ([Security.Principal.WindowsIdentity]::GetCurrent().Name) -LogonType Interactive -RunLevel Limited
$settings=New-ScheduledTaskSettingsSet -StartWhenAvailable -ExecutionTimeLimit (New-TimeSpan -Minutes 30) -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
$existing=Get-ScheduledTask -TaskName $name -ErrorAction SilentlyContinue
if($existing -and $existing.Description -ne 'Moc Cafe LocalDB backup with checksum and verification'){throw 'Task name already taken'}
Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Principal $who -Settings $settings -Description 'Moc Cafe LocalDB backup with checksum and verification' -Force | Out-Null
Get-ScheduledTask -TaskName $name | Select-Object TaskName,State
