using System;
using System.Collections.Generic;
using System.Web;
using System.Web.Script.Serialization;
using static N9_QLCAFE.CafeData;

namespace N9_QLCAFE
{
    public sealed class SePayStatus : IHttpHandler
    {
        public bool IsReusable { get { return false; } }

        public void ProcessRequest(HttpContext context)
        {
            context.Response.ContentType = "application/json";
            context.Response.SuppressFormsAuthenticationRedirect = true;
            context.Response.TrySkipIisCustomErrors = true;
            context.Response.Cache.SetCacheability(HttpCacheability.NoCache);
            context.Response.Cache.SetNoStore();
            if (context.User == null || !context.User.Identity.IsAuthenticated ||
                Query(@"SELECT 1 FROM taikhoan t JOIN nhanvien n ON n.MaNhanVien=t.MaNhanVien
                    WHERE t.TenDangNhap=@name AND t.DoiMatKhau=0 AND t.TrangThaiKhoa=0 AND n.TrangThaiLamViec='DangLamViec'
                    AND t.VaiTro IN ('Admin','QuanLy','ThuNgan')", Arg("@name", context.User.Identity.Name)).Rows.Count != 1)
            {
                context.Response.StatusCode = 401;
                context.Response.Write("{\"paid\":false,\"error\":\"unauthorized\"}");
                return;
            }
            string order = (context.Request.QueryString["don"] ?? "").Trim();
            string code = (context.Request.QueryString["code"] ?? "").Trim();
            var rows = Query(@"SELECT TOP 1 CASE WHEN q.TrangThai='ChoThanhToan' AND q.HanThanhToan<=GETDATE()
                    THEN 'HetHan' ELSE q.TrangThai END AS TrangThai,h.MaHoaDon FROM thanhtoanqr q
                LEFT JOIN hoadon h ON h.MaDonHang=q.MaDonHang AND h.MaThamChieuThanhToan=q.MaThamChieuThanhToan
                    AND h.PhuongThucThanhToan IN ('ChuyenKhoan','KetHop')
                WHERE q.MaDonHang=@order AND q.MaThamChieuThanhToan=@code", Arg("@order", order), Arg("@code", code));
            bool paid = rows.Rows.Count == 1 && Convert.ToString(rows.Rows[0]["TrangThai"]) == "DaThanhToan" && rows.Rows[0]["MaHoaDon"] != DBNull.Value;
            var result = new Dictionary<string, object> { { "paid", paid }, { "status", rows.Rows.Count == 1 ? Convert.ToString(rows.Rows[0]["TrangThai"]) : "KhongTimThay" } };
            if (paid) result["invoice"] = Convert.ToString(rows.Rows[0]["MaHoaDon"]);
            context.Response.Write(new JavaScriptSerializer().Serialize(result));
        }
    }
}
