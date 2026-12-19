using System;
using System.Collections.Generic;
using System.Configuration;
using static N9_QLCAFE.CafeData;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Script.Serialization;

namespace N9_QLCAFE
{
    public sealed class SePayWebhook : IHttpHandler
    {
        private const string CodePattern = @"(?<![A-Z0-9])CF[A-F0-9]{20}(?![A-Z0-9])";

        public bool IsReusable { get { return false; } }

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";
            context.Response.SuppressFormsAuthenticationRedirect = true;
            context.Response.TrySkipIisCustomErrors = true;
            try
            {
                if (context.Request.HttpMethod != "POST")
                    throw new WebhookException(405, "POST required.");
                if (context.Request.ContentLength > 65536)
                    throw new WebhookException(413, "Webhook quá lớn.");
                byte[] body;
                using (var input = context.Request.InputStream)
                using (var output = new MemoryStream())
                {
                    var buffer = new byte[8192];
                    int count;
                    while ((count = input.Read(buffer, 0, buffer.Length)) > 0)
                    {
                        if (output.Length + count > 65536) throw new WebhookException(413, "Webhook quá lớn.");
                        output.Write(buffer, 0, count);
                    }
                    body = output.ToArray();
                }
                VerifySignature(context.Request.Headers, body);
                var packet = ParsePacket(body);
                string result = Settle(packet);
                WriteJson(context, new { success = true, result = result });
            }
            catch (WebhookException ex)
            {
                context.Response.StatusCode = ex.StatusCode;
                WriteJson(context, new { success = false, error = ex.Message });
            }
            catch(Exception ex)
            {
                CafeLog.Error(ex);
                context.Response.StatusCode = 500;
                WriteJson(context, new { success = false, error = "Không thể xử lý webhook thanh toán." });
            }
        }

        private static Dictionary<string, object> ParsePacket(byte[] body)
        {
            if (body == null || body.Length == 0 || body.Length > 65536)
                throw new WebhookException(413, "Webhook không hợp lệ.");
            try
            {
                var raw = new UTF8Encoding(false, true).GetString(body);
                var data = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(raw);
                if (data == null) throw new FormatException();
                return data;
            }
            catch
            {
                throw new WebhookException(400, "Webhook cần JSON hợp lệ.");
            }
        }

        private static void VerifySignature(System.Collections.Specialized.NameValueCollection headers, byte[] body)
        {
            string secret = ReadSecret();
            string stamp = headers["X-SePay-Timestamp"] ?? "";
            string signature = headers["X-SePay-Signature"] ?? "";
            long unix;
            if (!long.TryParse(stamp, NumberStyles.None, CultureInfo.InvariantCulture, out unix))
                throw new WebhookException(401, "Thiếu timestamp webhook hợp lệ.");
            long now = DateTimeOffset.UtcNow.ToUnixTimeSeconds();
            if (Math.Abs(now - unix) > 300)
                throw new WebhookException(401, "Timestamp webhook đã hết hạn.");
            if (!Regex.IsMatch(signature, "^sha256=[A-Fa-f0-9]{64}$"))
                throw new WebhookException(401, "Thiếu chữ ký HMAC-SHA256.");

            byte[] prefix = Encoding.UTF8.GetBytes(stamp + ".");
            byte[] signed = new byte[prefix.Length + body.Length];
            Buffer.BlockCopy(prefix, 0, signed, 0, prefix.Length);
            Buffer.BlockCopy(body, 0, signed, prefix.Length, body.Length);
            string expected;
            using (var hmac = new HMACSHA256(Encoding.UTF8.GetBytes(secret)))
                expected = BitConverter.ToString(hmac.ComputeHash(signed)).Replace("-", "").ToLowerInvariant();
            if (!FixedEquals(expected, signature.Substring(7).ToLowerInvariant()))
                throw new WebhookException(401, "Chữ ký webhook không hợp lệ.");
        }

        private static string ReadSecret()
        {
            string path = Environment.ExpandEnvironmentVariables(ConfigurationManager.AppSettings["SePayWebhookSecretFile"] ?? "");
            if (!File.Exists(path))
                throw new WebhookException(503, "Chưa cấu hình khóa webhook SePay.");
            string secret = File.ReadAllText(path).Trim();
            if (secret.Length < 32 || secret.Contains("\n") || secret.Contains("\r"))
                throw new WebhookException(503, "Khóa webhook SePay không hợp lệ.");
            return secret;
        }

#if DEBUG
        internal static bool Simulate(string code,string employee)
        {
            if(!CafeDemo.Enabled || !HttpContext.Current.Request.IsLocal) return false;
            var rows=Query(@"SELECT TienPhaiTra FROM thanhtoanqr WHERE MaThamChieuThanhToan=@code AND MaNhanVien=@nv
                AND TrangThai='ChoThanhToan' AND HanThanhToan>GETDATE() AND NganHang='DEMO' AND TaiKhoanNhan='DEMO'",
                Arg("@code",code),Arg("@nv",employee));
            if(rows.Rows.Count!=1)return false;
            return Settle(new Dictionary<string,object>{
                {"id",DateTime.UtcNow.Ticks},{"gateway","DEMO"},{"accountNumber","DEMO"},
                {"transferType","in"},{"transferAmount",rows.Rows[0][0]},{"content",code}
            })=="paid";
        }
#endif
        private static string Settle(Dictionary<string, object> packet)
        {
            long id;
            decimal amount;
            if (!long.TryParse(Text(packet, "id"), NumberStyles.None, CultureInfo.InvariantCulture, out id) || id <= 0 ||
                !decimal.TryParse(Text(packet, "transferAmount"), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out amount) ||
                amount <= 0 || amount > 9999999999999999m || decimal.Truncate(amount) != amount ||
                Text(packet, "transferType") != "in")
                return "ignored";

            string combined = (Text(packet, "code") + " " + Text(packet, "content")).ToUpperInvariant();
            var codes = Regex.Matches(combined, CodePattern).Cast<Match>().Select(m => m.Value).Distinct().ToList();
            if (codes.Count != 1) return "unmatched";

            string account = Text(packet, "accountNumber").Trim();
            string sub = Text(packet, "subAccount").Trim();
            string gateway = NormalizeBank(Text(packet, "gateway"));
            string expectedAccount = ConfigurationManager.AppSettings["CafeQrAccount"];
            string expectedSub = ConfigurationManager.AppSettings["CafeQrSubAccount"] ?? "";
            if (string.IsNullOrWhiteSpace(expectedAccount) ||
                !string.Equals(account, expectedAccount, StringComparison.OrdinalIgnoreCase) ||
                !string.Equals(sub, expectedSub, StringComparison.OrdinalIgnoreCase) ||
                gateway != NormalizeBank(ConfigurationManager.AppSettings["CafeQrBank"]))
            {
                RecordException(id,codes[0],amount,"wrongAccount");
                return "review";
            }

            // The order/table locks follow cash checkout order. Re-read the intent after locking
            // so a concurrent edit, reassignment or cash payment cannot settle the old QR.
            var result = Query(@"SET XACT_ABORT ON; SET NOCOUNT ON;
                DECLARE @order varchar(30), @table int, @outcome varchar(20)='unmatched';
                SELECT @order=MaDonHang,@table=MaBan FROM thanhtoanqr WHERE MaThamChieuThanhToan=@code;
                IF @order IS NULL BEGIN
                    BEGIN TRAN;
                    IF NOT EXISTS(SELECT 1 FROM DoiSoat WITH(UPDLOCK,HOLDLOCK) WHERE MaGD=@tx)
                        INSERT DoiSoat(MaGD,MaQR,SoTien,KetQua) VALUES(@tx,@code,@amount,'unmatched');
                    COMMIT; SELECT @outcome; RETURN;
                END;
                BEGIN TRAN;
                DECLARE @tableState nvarchar(30), @active bit=0, @state varchar(20), @expires datetime;
                IF @table IS NOT NULL
                    SELECT @tableState=TrangThai FROM banan WITH (UPDLOCK,HOLDLOCK) WHERE MaBan=@table;
                SELECT @active=1 FROM donhang WITH (UPDLOCK,HOLDLOCK)
                    WHERE MaDonHang=@order AND TrangThaiDon='DangPhucVu'
                    AND (MaBan=@table OR (MaBan IS NULL AND @table IS NULL));
                SELECT @state=TrangThai,@expires=HanThanhToan FROM thanhtoanqr WITH (UPDLOCK,HOLDLOCK)
                    WHERE MaDonHang=@order AND MaThamChieuThanhToan=@code;
                IF EXISTS(SELECT 1 FROM DoiSoat WITH(UPDLOCK,HOLDLOCK) WHERE MaGD=@tx) OR EXISTS (SELECT 1 FROM thanhtoanqr WITH (UPDLOCK,HOLDLOCK) WHERE MaGiaoDich=@tx)
                    SET @outcome='duplicate';
                ELSE IF @state='DaThanhToan' SET @outcome='extra';
                ELSE IF @expires<=GETDATE() SET @outcome='expired';
                ELSE IF @state='ChoThanhToan' AND @active=1 AND (@table IS NULL OR @tableState='DangPhucVu')
                    AND NOT EXISTS (SELECT 1 FROM hoadon WITH (UPDLOCK,HOLDLOCK) WHERE MaDonHang=@order)
                    AND EXISTS (SELECT 1 FROM thanhtoanqr q WHERE q.MaDonHang=@order AND q.NganHang=@bank
                        AND q.TaiKhoanNhan=@recipient AND q.TienPhaiTra=@amount AND q.TongTienMon-q.GiamGia=@amount+q.TienMatGop
                        AND q.TongTienMon=(SELECT SUM(ThanhTien) FROM chitietdonhang WITH (HOLDLOCK) WHERE MaDonHang=@order))
                BEGIN
                    INSERT hoadon (CaId,MaHoaDon,NgayGioThanhToan,TongTienMon,GiamGia,TienPhaiTra,TienMatGop,PhuongThucThanhToan,
                        MaDonHang,MaNhanVienThuNgan,MaThamChieuThanhToan,NganHangThanhToan,TaiKhoanNhanThanhToan)
                    SELECT CaId,@invoice,GETDATE(),TongTienMon,GiamGia,TienPhaiTra+TienMatGop,TienMatGop,IIF(TienMatGop>0,'KetHop','ChuyenKhoan'),
                        MaDonHang,MaNhanVien,MaThamChieuThanhToan,NganHang,TaiKhoanNhan
                    FROM thanhtoanqr WHERE MaDonHang=@order;
                    UPDATE thanhtoanqr SET TrangThai='DaThanhToan',MaGiaoDich=@tx,NgayThanhToan=GETDATE() WHERE MaDonHang=@order;
                    UPDATE donhang SET TrangThaiDon='DaThanhToan' WHERE MaDonHang=@order;
                    UPDATE banan SET TrangThai='Trong' WHERE MaBan=@table;
                    SET @outcome='paid';
                END
                ELSE SET @outcome='review';
                IF NOT EXISTS(SELECT 1 FROM DoiSoat WITH(UPDLOCK,HOLDLOCK) WHERE MaGD=@tx)
                    INSERT DoiSoat(MaGD,MaQR,SoTien,KetQua) VALUES(@tx,@code,@amount,@outcome);
                COMMIT; SELECT @outcome;",
                Arg("@code", codes[0]), Arg("@tx", id.ToString(CultureInfo.InvariantCulture)),
                Arg("@amount", amount), Arg("@bank", gateway), Arg("@recipient", sub.Length == 0 ? account : sub),
                Arg("@invoice", "HD" + Guid.NewGuid().ToString("N").Substring(0, 28)));
            return Convert.ToString(result.Rows[0][0]);
        }

        private static void RecordException(long id,string code,decimal amount,string result)
        {
            Execute(@"SET XACT_ABORT ON; BEGIN TRAN;
                IF NOT EXISTS(SELECT 1 FROM DoiSoat WITH(UPDLOCK,HOLDLOCK) WHERE MaGD=@tx)
                    INSERT DoiSoat(MaGD,MaQR,SoTien,KetQua) VALUES(@tx,@code,@amount,@result);
                COMMIT;", Arg("@tx",id.ToString(CultureInfo.InvariantCulture)),Arg("@code",code),Arg("@amount",amount),Arg("@result",result));
        }

        private static string Text(Dictionary<string, object> values, string key)
        {
            object value;
            return values != null && values.TryGetValue(key, out value) && value != null ? Convert.ToString(value, CultureInfo.InvariantCulture) : "";
        }

        private static string NormalizeBank(string value)
        {
            string bank = (value ?? "").Trim().ToUpperInvariant();
            return bank == "970418" ? "BIDV" : bank;
        }

        private static bool FixedEquals(string left, string right)
        {
            byte[] a = Encoding.ASCII.GetBytes(left ?? "");
            byte[] b = Encoding.ASCII.GetBytes(right ?? "");
            if (a.Length != b.Length) return false;
            int different = 0;
            for (int i = 0; i < a.Length; i++) different |= a[i] ^ b[i];
            return different == 0;
        }

        private static void WriteJson(HttpContext context, object value)
        {
            context.Response.Write(new JavaScriptSerializer().Serialize(value));
        }

        private sealed class WebhookException : Exception
        {
            public int StatusCode { get; private set; }
            public WebhookException(int statusCode, string message) : base(message) { StatusCode = statusCode; }
        }
    }
}
