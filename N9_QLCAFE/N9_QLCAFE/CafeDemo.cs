using System;
using System.Configuration;
using System.Data.SqlClient;
using System.IO;
using System.Text.RegularExpressions;
using System.Web;

namespace N9_QLCAFE
{
    public static class CafeDemo
    {
        public static bool Enabled
        {
            get
            {
#if DEBUG
                if (ConfigurationManager.AppSettings["CafeLocalDemo"] != "true") return false;
                var db = new SqlConnectionStringBuilder(ConfigurationManager.ConnectionStrings["quanlyquancafeConnectionString"].ConnectionString);
                return db.IntegratedSecurity && db.DataSource == @".\SQLEXPRESS" &&
                    db.InitialCatalog == "MocCafe_Nhom9_Demo" && string.IsNullOrEmpty(db.AttachDBFilename) &&
                    ConfigurationManager.AppSettings["CafeQrAccount"] == "DEMO";
#else
                return false;
#endif
            }
        }

        public static void Start(HttpContext ctx)
        {
            if (ConfigurationManager.AppSettings["CafeLocalDemo"] != "true") return;
            if (!Enabled || !ctx.Request.IsLocal)
            {
                ctx.Response.StatusCode=403;
                ctx.Response.TrySkipIisCustomErrors=true;
                ctx.Response.Write("Chỉ mở bản thử tại localhost với cấu hình Debug và SQL Server Express của nhóm.");
                ctx.ApplicationInstance.CompleteRequest();
                return;
            }
#if DEBUG
            if (ready) return;
            lock (gate)
            {
                if (ready) return;
                try { Prepare(); ready=true; }
                catch(Exception e)
                {
                    CafeLog.Error(e);
                    ctx.Response.StatusCode=503;
                    ctx.Response.TrySkipIisCustomErrors=true;
                    ctx.Response.ContentType="text/plain; charset=utf-8";
                    ctx.Response.Write("Chưa mở được dữ liệu thử Mộc Café. Kiểm tra SQL Server Express 2017 trở lên trong Visual Studio Installer, sau đó tải lại trang.\r\n"+e.GetBaseException().Message);
                    ctx.ApplicationInstance.CompleteRequest();
                }
            }
#endif
        }

#if DEBUG
        private static volatile bool ready;
        private static readonly object gate=new object();
        private static void Execute(SqlConnection db,string sql)
        {
            using(var cmd=new SqlCommand(sql,db){CommandTimeout=90})cmd.ExecuteNonQuery();
        }
        private static string Resource(string name)
        {
            using(var stream=typeof(CafeDemo).Assembly.GetManifestResourceStream("MocCafe."+name+".sql"))
            using(var reader=new StreamReader(stream))return reader.ReadToEnd();
        }
        private static void Run(SqlConnection db,string sql)
        {
            foreach(string batch in Regex.Split(sql,@"(?im)^\s*GO\s*$"))
                if(!string.IsNullOrWhiteSpace(batch))Execute(db,batch);
        }
        private static void Prepare()
        {
            var options=new SqlConnectionStringBuilder(ConfigurationManager.ConnectionStrings["quanlyquancafeConnectionString"].ConnectionString)
                { InitialCatalog="master", ConnectTimeout=45, Pooling=false };
            using(var db=new SqlConnection(options.ConnectionString))
            {
                db.Open();
                Execute(db,@"IF CONVERT(int,SERVERPROPERTY('ProductMajorVersion'))<14 THROW 50001,N'Cần SQL Server Express 2017 trở lên.',1;
                    DECLARE @lock int;
                    EXEC @lock=sp_getapplock @Resource=N'MocCafe_Nhom9_Demo_Setup',@LockMode='Exclusive',@LockOwner='Session',@LockTimeout=60000;
                    IF @lock<0 THROW 50001,N'Đang tạo dữ liệu ở cửa sổ khác. Hãy tải lại.',1;
                    IF DB_ID(N'MocCafe_Nhom9_Demo') IS NULL EXEC(N'CREATE DATABASE [MocCafe_Nhom9_Demo]');");
                db.ChangeDatabase("MocCafe_Nhom9_Demo");
                // Everything after database creation commits together. Never rebuild an existing user database.
                using(var check=new SqlCommand(@"SELECT CASE WHEN OBJECT_ID('dbo.CafeDemoReady') IS NOT NULL THEN 1
                    WHEN EXISTS(SELECT 1 FROM sys.tables WHERE is_ms_shipped=0) THEN -1 ELSE 0 END",db))
                {
                    int status=(int)check.ExecuteScalar();
                    if(status==1)return;
                    if(status<0)throw new InvalidOperationException("MocCafe_Nhom9_Demo đã có dữ liệu khác. Hệ thống giữ nguyên dữ liệu.");
                }
                var schema=Resource("Schema");
                const string marker="USE [quanlyquancafe]";
                int start=schema.IndexOf(marker,StringComparison.OrdinalIgnoreCase);
                if(start<0)throw new InvalidDataException("Thiếu phần tạo bảng mẫu.");
                Execute(db,"SET XACT_ABORT ON; BEGIN TRAN;");
                Run(db,schema.Substring(start+marker.Length));
                Run(db,Resource("Operations"));
                Run(db,Resource("Sales"));
                Run(db,Resource("Demo"));
                Execute(db,"COMMIT;");
            }
        }
#endif
    }
}
