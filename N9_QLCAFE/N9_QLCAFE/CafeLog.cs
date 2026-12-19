using System;
using System.IO;
using System.Linq;
using System.Web;
using System.Web.Caching;
namespace N9_QLCAFE
{
    public static class CafeLog
    {
        private static readonly object Gate = new object();
        internal static bool Allow(string key,int max,int minutes)
        {
            lock(Gate)
            {
                var cache=HttpRuntime.Cache;
                var count=cache[key] as int[];
                if(count==null) {
                    count=new int[1];
                    cache.Insert(key,count,null,DateTime.UtcNow.AddMinutes(minutes),Cache.NoSlidingExpiration);
                }
                return ++count[0]<=max;
            }
        }
        internal static bool IsImage(Stream stream,string ext)
        {
            if (!stream.CanSeek) return false;
            long start=stream.Position;
            var prefix=new byte[12];
            try {
                if (stream.Read(prefix,0,12)!=12) return false;
                var tag=System.Text.Encoding.ASCII.GetString(prefix);
                switch(ext)
                {
                    case ".jpg": case ".jpeg": return prefix[0]==255 && prefix[1]==216 && prefix[2]==255;
                    case ".png": return prefix.Take(8).SequenceEqual(new byte[]{137,80,78,71,13,10,26,10});
                    case ".gif": return tag.StartsWith("GIF87a")||tag.StartsWith("GIF89a");
                    case ".webp": return tag.StartsWith("RIFF")&&tag.Substring(8,4)=="WEBP";
                    default: return false;
                }
            } finally {stream.Position=start;}
        }

        public static string Error(Exception error)
        {
            string id=Guid.NewGuid().ToString("N").Substring(0,10);
            try {
                string folder=HttpContext.Current.Server.MapPath("~/App_Data/Logs");
                Directory.CreateDirectory(folder);
                lock(Gate) File.AppendAllText(Path.Combine(folder,DateTime.UtcNow.ToString("yyyyMMdd")+".log"),
                    DateTime.UtcNow.ToString("o")+" "+id+" "+error.GetBaseException().GetType().Name+" "+
                    HttpContext.Current.Request.Path+" "+error.GetBaseException().StackTrace+Environment.NewLine);
            } catch { System.Diagnostics.Trace.TraceError("Cafe error {0}",id); }
            return "Vui lòng thử lại. Mã lỗi "+id;
        }
    }
}
