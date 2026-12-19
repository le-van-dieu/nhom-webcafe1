param([string]$Connection='Data Source=(localdb)\SQLEXPRESS;Initial Catalog=quanlyquancafe;Integrated Security=True',
      [string]$Folder="E:\CV Ung Dung\MocCafe\Backups")
$ErrorActionPreference='Stop'
New-Item -ItemType Directory -Force -Path $Folder | Out-Null
$folderItem=Get-Item -LiteralPath $Folder
$acl=Get-Acl -LiteralPath $folderItem.FullName
if (!$acl.AreAccessRulesProtected) {
$acl.SetAccessRuleProtection($true,$false)
$sid=[Security.Principal.WindowsIdentity]::GetCurrent().User
foreach($principal in @($sid, [Security.Principal.SecurityIdentifier]::new('S-1-5-18'))){
    $acl.SetAccessRule([Security.AccessControl.FileSystemAccessRule]::new($principal,'FullControl','ContainerInherit,ObjectInherit','None','Allow'))
}
Set-Acl -LiteralPath $folderItem.FullName -AclObject $acl
}
$db=[Data.SqlClient.SqlConnection]::new($Connection)
try {
    $db.Open()
    $file=Join-Path $folderItem.FullName ($db.Database+'_'+(Get-Date -Format 'yyyyMMdd_HHmmss_fff')+'.bak')
    $cmd=$db.CreateCommand()
    $cmd.CommandTimeout=600
    $cmd.CommandText='DECLARE @db sysname=DB_NAME(); BACKUP DATABASE @db TO DISK=@path WITH COPY_ONLY,CHECKSUM; RESTORE VERIFYONLY FROM DISK=@path WITH CHECKSUM;'
    [void]$cmd.Parameters.AddWithValue('@path',$file)
    [void]$cmd.ExecuteNonQuery()
    Write-Output $file
} finally { $db.Dispose() }
