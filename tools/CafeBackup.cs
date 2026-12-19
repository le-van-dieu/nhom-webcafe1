// LocalDB only. Run with the Windows identity which owns the database.
using System;
using System.IO;
using System.Data.SqlClient;
using System.IO.Compression;
using System.Security.AccessControl;
using System.Security.Principal;
using System.Linq;

internal static class CafeBackup
{
    // A scheduled process may have a different LocalDB registry view from IIS Express.
    // Use the current pipe of this specific local instance only, never a remote host.
    static SqlConnection Connect()
    {
        var builder=new SqlConnectionStringBuilder();
        builder.DataSource=@"(localdb)\SQLEXPRESS";
        builder.IntegratedSecurity=true;
        builder.InitialCatalog="quanlyquancafe";
        builder.ConnectTimeout=6;
        var db=new SqlConnection(builder.ConnectionString);
        try { db.Open(); return db; }
        catch(SqlException) { db.Dispose(); }
        string source=Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"instance-log.txt");
        if(!File.Exists(source)) throw new InvalidOperationException("LocalDB not available.");
        string log=File.ReadAllText(source).Trim();
        if(!Path.IsPathRooted(log) || !log.EndsWith(@"\SQLEXPRESS\error.log",StringComparison.OrdinalIgnoreCase))
            throw new InvalidOperationException("Invalid instance log.");
        string instance=null;
        using(var file=File.Open(log,FileMode.Open,FileAccess.Read,FileShare.ReadWrite|FileShare.Delete))
        using(var reader=new StreamReader(file,System.Text.Encoding.Unicode))
        {
            string line;
            while((line=reader.ReadLine())!=null) {
                if (!line.Contains("Server local connection provider is ready")) continue;
                var m=System.Text.RegularExpressions.Regex.Match(line,@"LOCALDB#[0-9A-Fa-f]{8}\\tsql\\query");
                if(m.Success) instance=m.Value;
            }
        }
        if(instance==null) throw new InvalidOperationException("Open Cafe in IIS Express first.");
        builder.DataSource=@"np:\\.\pipe\"+instance;
        db=new SqlConnection(builder.ConnectionString);
        db.Open();
        return db;
    }

    static int Main(string[] args)
    {
        var dir = Path.Combine(AppDomain.CurrentDomain.BaseDirectory,"Backups");
        Directory.CreateDirectory(dir);
        var acl = new DirectorySecurity();
        acl.SetAccessRuleProtection(true,false);
        foreach (var sid in new[]{WindowsIdentity.GetCurrent().User,new SecurityIdentifier("S-1-5-18")})
            acl.AddAccessRule(new FileSystemAccessRule(sid,FileSystemRights.FullControl,
                InheritanceFlags.ContainerInherit|InheritanceFlags.ObjectInherit,PropagationFlags.None,AccessControlType.Allow));
        Directory.SetAccessControl(dir,acl);
        var name = "MocCafe_"+DateTime.Now.ToString("yyyyMMdd_HHmmss_fff");
        string path = Path.Combine(dir,name);
        try
        {
            using (var db=Connect())
            using (var cmd=db.CreateCommand())
            {
                cmd.CommandTimeout=600;
                cmd.CommandText="BACKUP DATABASE [quanlyquancafe] TO DISK=@file WITH COPY_ONLY,CHECKSUM; RESTORE VERIFYONLY FROM DISK=@file WITH CHECKSUM;";
                cmd.Parameters.AddWithValue("@file",path+".bak");
                cmd.ExecuteNonQuery();
            }
            if (args.Length!=1 || !Directory.Exists(Path.Combine(args[0],"Hinhanh")))
                throw new DirectoryNotFoundException("Web root");
            using(var zip=ZipFile.Open(path+".zip",ZipArchiveMode.Create))
            {
                foreach(var relative in new[]{ "Hinhanh","Content/avatars","App_Data/Issues" })
                {
                    var folder=Path.Combine(args[0],relative);
                    if (!Directory.Exists(folder)) continue;
                    foreach(var file in Directory.GetFiles(folder))
                        zip.CreateEntryFromFile(file,relative+"/"+Path.GetFileName(file));
                }
            }
            File.WriteAllText(path+".ok","Verified database and saved uploads.");
            // Only expire complete sets created by this utility. Retain at least 30 good copies.
            foreach (var marker in Directory.GetFiles(dir,"MocCafe_????????_??????_???.ok")
                .OrderByDescending(x=>x).Skip(30).Where(x=>File.GetLastWriteTimeUtc(x)<DateTime.UtcNow.AddDays(-30)))
            {
                foreach(var ext in new[]{".bak",".zip",".ok"}) File.Delete(Path.ChangeExtension(marker,ext));
            }
            return 0;
        }
        catch(Exception ex)
        {
            File.AppendAllText(Path.Combine(dir,"backup-errors.log"),name+" "+ex.GetType().Name+" "+ex.Message+Environment.NewLine);
            return 1;
        }
    }
}
