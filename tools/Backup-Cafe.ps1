param([string]$Connection='Data Source=.\SQLEXPRESS;Initial Catalog=quanlyquancafe;Integrated Security=True',
      [string]$Folder="E:\CV Ung Dung\MocCafe\Backups")
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Force -Path $Folder | Out-Null
$folderItem=Get-Item -LiteralPath $Folder
$acl=Get-Acl -LiteralPath $folderItem.FullName
if (!$acl.AreAccessRulesProtected) {
$acl.SetAccessRuleProtection($true,$false)
$sid=[Security.Principal.WindowsIdentity]::GetCurrent().User
foreach($principal in @($sid, [Security.Principal.SecurityIdentifier]::new('S-1-5-18'), [Security.Principal.NTAccount]::new('NT SERVICE\MSSQL$SQLEXPRESS'))){
    $acl.SetAccessRule([Security.AccessControl.FileSystemAccessRule]::new($principal,'FullControl','ContainerInherit,ObjectInherit','None','Allow'))
}
Set-Acl -LiteralPath $folderItem.FullName -AclObject $acl
}
$db=[Data.SqlClient.SqlConnection]::new($Connection)
$sqlFile=$null
try {
    $db.Open()
    $cmd=$db.CreateCommand()
    $sqlFolder=Join-Path $folderItem.FullName 'SqlStaging'
    New-Item -ItemType Directory -Force -Path $sqlFolder | Out-Null
    $stamp=Get-Date -Format 'yyyyMMdd_HHmmss_fff'
    $sqlFile=Join-Path $sqlFolder ($db.Database+'_'+$stamp+'.bak')
    $file=Join-Path $folderItem.FullName ($db.Database+'_'+$stamp+'.bak')
    $cmd.CommandTimeout=600
    $cmd.CommandText='DECLARE @db sysname=DB_NAME(); BACKUP DATABASE @db TO DISK=@path WITH COPY_ONLY,CHECKSUM; RESTORE VERIFYONLY FROM DISK=@path WITH CHECKSUM;'
    [void]$cmd.Parameters.AddWithValue('@path',$sqlFile)
    [void]$cmd.ExecuteNonQuery()
    [IO.File]::Copy($sqlFile,$file,$true)
    Write-Output $file
} finally {
    if ($sqlFile -and (Test-Path -LiteralPath $sqlFile)) { Remove-Item -LiteralPath $sqlFile -Force -ErrorAction SilentlyContinue }
    $db.Dispose()
}
