param([string]$Connection='Data Source=(localdb)\SQLEXPRESS;Initial Catalog=quanlyquancafe;Integrated Security=True')
$ErrorActionPreference='Stop'
$db=[Data.SqlClient.SqlConnection]::new($Connection)
try {
    $db.Open()
    $cmd=$db.CreateCommand()
    $cmd.CommandText="SELECT COL_LENGTH('dbo.chitietdonhang','DongId')"
    $scripts=if($cmd.ExecuteScalar() -is [DBNull]){ @('20261219_operations.sql','20261219_sales.sql') } else { @('20261219_sales.sql') }
    foreach($file in $scripts){
        $script=Get-Content (Join-Path $PSScriptRoot "..\migrations\$file") -Raw -Encoding UTF8
        foreach($batch in ($script -split '(?im)^GO\s*$')){
            if($batch.Trim()){ $cmd.CommandText=$batch; [void]$cmd.ExecuteNonQuery() }
        }
    }
    $cmd.CommandText="SELECT COL_LENGTH('dbo.taikhoan','MatKhau')"
    if($cmd.ExecuteScalar() -isnot [DBNull]){
        $tx=$db.BeginTransaction()
        $cmd.Transaction=$tx
        $cmd.CommandText='SELECT TenDangNhap,MatKhauHash,MatKhau FROM dbo.taikhoan WITH (TABLOCKX) WHERE MatKhau IS NOT NULL'
        $rows=[Data.DataTable]::new()
        $rows.Load($cmd.ExecuteReader())
        foreach($row in $rows.Rows){
            if ($row.MatKhauHash -notmatch '^[0-9a-f]{64}$') {continue}
            $sha=[Security.Cryptography.SHA256]::Create()
            $actual=[BitConverter]::ToString($sha.ComputeHash([Text.Encoding]::UTF8.GetBytes($row.MatKhau))).Replace('-','')
            $sha.Dispose()
            if($actual -ne $row.MatKhauHash){continue}
            $k=[Security.Cryptography.Rfc2898DeriveBytes]::new([string]$row.MatKhau,16,600000,[Security.Cryptography.HashAlgorithmName]::SHA256)
            $hash='pbkdf2v2$'+[Convert]::ToBase64String($k.Salt)+'$'+[Convert]::ToBase64String($k.GetBytes(32))
            $k.Dispose()
            $cmd.CommandText='UPDATE taikhoan SET MatKhauHash=@hash WHERE TenDangNhap=@name'
            $cmd.Parameters.Clear()
            [void]$cmd.Parameters.AddWithValue('@hash',$hash)
            [void]$cmd.Parameters.AddWithValue('@name',$row.TenDangNhap)
            [void]$cmd.ExecuteNonQuery()
        }
        $cmd.Parameters.Clear()
        $cmd.CommandText='UPDATE taikhoan SET MatKhau=NULL; ALTER TABLE dbo.taikhoan DROP COLUMN MatKhau;'
        [void]$cmd.ExecuteNonQuery()
        $tx.Commit()
    }
    Write-Output ('Updated '+$db.Database)
} finally { $db.Dispose() }
