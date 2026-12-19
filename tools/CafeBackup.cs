using System;
using System.IO;
using System.Data.SqlClient;
using System.IO.Compression;
using System.Security.AccessControl;
using System.Security.Principal;
using System.Linq;
using System.Xml.Linq;

internal static class CafeBackup
{
    static string DatabaseFromSite(string site)
    {
        var config=Path.Combine(site,"Web.config");
        if(!File.Exists(config)) throw new FileNotFoundException("Web.config not found.",config);
        var doc=XDocument.Load(config);
        var node=doc.Descendants("connectionStrings").Elements("add")
            .FirstOrDefault(x=>(string)x.Attribute("name")=="quanlyquancafeConnectionString");
        if(node==null) throw new InvalidOperationException("Connection string not found.");
        var builder=new SqlConnectionStringBuilder((string)node.Attribute("connectionString"));
        if(!builder.IntegratedSecurity || !string.Equals(builder.DataSource,@".\SQLEXPRESS",StringComparison.OrdinalIgnoreCase))
            throw new InvalidOperationException("Web.config must use SQL Server Express .\\SQLEXPRESS.");
        if(string.IsNullOrWhiteSpace(builder.InitialCatalog) || builder.InitialCatalog.Length>128)
            throw new InvalidOperationException("Invalid database name.");
        return builder.InitialCatalog;
    }

    static SqlConnection Connect(string database)
    {
        var builder=new SqlConnectionStringBuilder {
            DataSource=@".\SQLEXPRESS", IntegratedSecurity=true,
            InitialCatalog=database, ConnectTimeout=10
        };
        var db=new SqlConnection(builder.ConnectionString);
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
        acl.AddAccessRule(new FileSystemAccessRule(new NTAccount("NT SERVICE", "MSSQL$SQLEXPRESS"),FileSystemRights.FullControl,
            InheritanceFlags.ContainerInherit|InheritanceFlags.ObjectInherit,PropagationFlags.None,AccessControlType.Allow));
        Directory.SetAccessControl(dir,acl);
        var sqlStaging=Path.Combine(dir,"SqlStaging");
        Directory.CreateDirectory(sqlStaging);
        var name = "MocCafe_"+DateTime.Now.ToString("yyyyMMdd_HHmmss_fff");
        string path = Path.Combine(dir,name);
        string sqlBackupPath = null;
        try
        {
            if(args.Length!=1) throw new ArgumentException("Web root is required.");
            string site=args[0], database=DatabaseFromSite(site);
            sqlBackupPath = Path.Combine(sqlStaging, name + ".bak");
            using (var db=Connect(database))
            using (var cmd=db.CreateCommand())
            {
                cmd.CommandTimeout=600;
                var safe=database.Replace("]", "]]" );
                cmd.CommandText="BACKUP DATABASE ["+safe+"] TO DISK=@file WITH COPY_ONLY,CHECKSUM; RESTORE VERIFYONLY FROM DISK=@file WITH CHECKSUM;";
                cmd.Parameters.AddWithValue("@file",sqlBackupPath);
                cmd.ExecuteNonQuery();
            }
            File.Copy(sqlBackupPath, path + ".bak", true);
            if (!Directory.Exists(Path.Combine(site,"Hinhanh"))) throw new DirectoryNotFoundException("Web root");
            using(var zip=ZipFile.Open(path+".zip",ZipArchiveMode.Create))
            {
                foreach(var relative in new[]{ "Hinhanh","Content/avatars","App_Data/Issues" })
                {
                    var folder=Path.Combine(site,relative);
                    if (!Directory.Exists(folder)) continue;
                    foreach(var file in Directory.GetFiles(folder)) zip.CreateEntryFromFile(file,relative+"/"+Path.GetFileName(file));
                }
            }
            File.WriteAllText(path+".ok","Verified SQL Express database "+database+" and saved uploads.");
            foreach (var marker in Directory.GetFiles(dir,"MocCafe_????????_??????_???.ok")
                .OrderByDescending(x=>x).Skip(30).Where(x=>File.GetLastWriteTimeUtc(x)<DateTime.UtcNow.AddDays(-30)))
                foreach(var ext in new[]{".bak",".zip",".ok"}) File.Delete(Path.ChangeExtension(marker,ext));
            return 0;
        }
        catch(Exception ex)
        {
            File.AppendAllText(Path.Combine(dir,"backup-errors.log"),name+" "+ex.GetType().Name+" "+ex.Message+Environment.NewLine);
            return 1;
        }
        finally
        {
            if (!string.IsNullOrWhiteSpace(sqlBackupPath))
                try { if (File.Exists(sqlBackupPath)) File.Delete(sqlBackupPath); } catch { }
        }
    }
}
