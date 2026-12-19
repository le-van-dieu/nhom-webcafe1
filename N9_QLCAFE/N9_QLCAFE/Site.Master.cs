using System;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web;
using System.Web.Security;
using System.Web.UI;

namespace N9_QLCAFE
{
    public partial class SiteMaster : MasterPage
    {
        protected string AccountName { get; private set; }
        protected string AccountRole { get; private set; }
        protected string EmployeeName { get; private set; }
        protected string AvatarUrl { get; private set; }
        protected internal bool CanManageBusiness => AccountRole == "Admin" || AccountRole == "QuanLy";

        protected internal bool CanCollect => CanManageBusiness || AccountRole == "ThuNgan";

        protected internal static string HomeFor(string role)
        {
            return role == "Admin" || role == "QuanLy" ? "Default.aspx" : "GoiMonThanhToan.aspx";
        }

        protected bool CanAccess(string page)
        {
            switch (page.ToLowerInvariant())
            {
                case "khachhang.aspx": return CanCollect;
                case "default.aspx": return AccountRole == "Admin" || AccountRole == "QuanLy";
                case "nhanvientaikhoan.aspx":
                case "kiemthunghiemthu.aspx": return AccountRole == "Admin";
                default: return AccountRole == "Admin" || AccountRole == "QuanLy" ||
                    AccountRole == "ThuNgan" || AccountRole == "NhanVien";
            }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            AccountName = Context.User.Identity.IsAuthenticated ? Context.User.Identity.Name : null;
            var rows = AccountName == null ? null : CafeData.Query(@"SELECT t.VaiTro,t.MaNhanVien,n.HoTen
                FROM taikhoan t JOIN nhanvien n ON n.MaNhanVien=t.MaNhanVien
                WHERE t.TenDangNhap=@name AND t.DoiMatKhau=0 AND t.TrangThaiKhoa=0 AND n.TrangThaiLamViec=N'DangLamViec'",
                CafeData.Arg("@name", AccountName));
            if (rows == null || rows.Rows.Count != 1)
            {
                SignOut(this, EventArgs.Empty);
                return;
            }

            AccountRole = (string)rows.Rows[0]["VaiTro"];
            EmployeeName = (string)rows.Rows[0]["HoTen"];
            AvatarUrl = ResolveAvatarUrl(AccountName);
            Session["MaNhanVien"] = (string)rows.Rows[0]["MaNhanVien"];
            Page.ViewStateUserKey = AccountName + ":" + Session.SessionID;
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            if (!CanAccess(Path.GetFileName(Request.AppRelativeCurrentExecutionFilePath)))
                throw new HttpException(403, "Bạn không có quyền truy cập trang này.");
        }

        protected void SignOut(object sender, EventArgs e)
        {
            FormsAuthentication.SignOut();
            Session.Clear();
            Session.Abandon();
            Response.Redirect("Login.aspx");
        }

        protected void ChangePassword(object sender, EventArgs e)
        {
            var current = Request.Form["currentPassword"] ?? "";
            var next = Request.Form["newPassword"] ?? "";
            var confirm = Request.Form["confirmPassword"] ?? "";
            var rows = CafeData.Query("SELECT MatKhauHash FROM taikhoan WHERE TenDangNhap=@name", CafeData.Arg("@name", AccountName));
            if (string.IsNullOrWhiteSpace(next) || current == next || next.Length < 12 || next.Length > 256 || next != confirm)
            {
                passwordMessage.Text = "Mật khẩu mới cần từ 12 đến 256 ký tự và trùng với phần xác nhận.";
            }
            else if (rows.Rows.Count != 1 || !CafeData.VerifyPassword(current, (string)rows.Rows[0][0]))
            {
                passwordMessage.Text = "Mật khẩu hiện tại không đúng.";
            }
            else
            {
                int updated = CafeData.Execute(@"UPDATE taikhoan SET MatKhauHash=@next,DoiMatKhau=0
                    WHERE TenDangNhap=@name AND MatKhauHash=@previous",
                    CafeData.Arg("@next", CafeData.HashPassword(next)), CafeData.Arg("@name", AccountName),
                    CafeData.Arg("@previous", rows.Rows[0][0]));
                passwordMessage.Text = updated == 1 ? "Đã đổi mật khẩu." : "Mật khẩu vừa thay đổi. Vui lòng thử lại.";
            }
            passwordMessage.Visible = true;
        }

        private string SafeAvatarKey(string accountName)
        {
            return Regex.Replace(accountName ?? "user", @"[^a-zA-Z0-9_-]", "_");
        }

        private string ResolveAvatarUrl(string accountName)
        {
            string dir = Server.MapPath("~/Content/avatars");
            if (Directory.Exists(dir))
            {
                string key = SafeAvatarKey(accountName);
                var match = Directory.GetFiles(dir, key + ".*")
                    .FirstOrDefault(f => new[] { ".jpg", ".jpeg", ".png", ".webp" }.Contains(Path.GetExtension(f).ToLowerInvariant()));
                if (match != null)
                    return "Content/avatars/" + Path.GetFileName(match) + "?v=" + File.GetLastWriteTimeUtc(match).Ticks;
            }
            return "Content/moc-avatar.jpg";
        }

        protected void ChangeAvatar(object sender, EventArgs e)
        {
            if (!fuAvatar.HasFile)
            {
                passwordMessage.Text = "Vui lòng chọn file ảnh (.jpg, .png, .webp).";
                passwordMessage.Visible = true;
                return;
            }
            string ext = Path.GetExtension(fuAvatar.FileName).ToLowerInvariant();
            if (!new[] { ".jpg", ".jpeg", ".png", ".webp" }.Contains(ext))
            {
                passwordMessage.Text = "Định dạng ảnh không hợp lệ. Chỉ hỗ trợ JPG, PNG hoặc WEBP.";
                passwordMessage.Visible = true;
                return;
            }
            if (!CafeLog.IsImage(fuAvatar.PostedFile.InputStream,ext))
            {
                passwordMessage.Text="Nội dung ảnh không hợp lệ.";
                passwordMessage.Visible=true;
                return;
            }
            if (fuAvatar.PostedFile.ContentLength > 2 * 1024 * 1024)
            {
                passwordMessage.Text = "Ảnh đại diện tối đa 2 MB.";
                passwordMessage.Visible = true;
                return;
            }
            string dir = Server.MapPath("~/Content/avatars");
            Directory.CreateDirectory(dir);
            string key = SafeAvatarKey(AccountName);
            foreach (var old in Directory.GetFiles(dir, key + ".*"))
                File.Delete(old);
            fuAvatar.SaveAs(Path.Combine(dir, key + ext));
            AvatarUrl = ResolveAvatarUrl(AccountName);
            passwordMessage.Text = "Đã cập nhật ảnh đại diện thành công.";
            passwordMessage.Visible = true;
        }

        protected void ResetAvatar(object sender, EventArgs e)
        {
            string dir = Server.MapPath("~/Content/avatars");
            if (Directory.Exists(dir))
            {
                string key = SafeAvatarKey(AccountName);
                foreach (var old in Directory.GetFiles(dir, key + ".*"))
                    File.Delete(old);
            }
            AvatarUrl = "Content/moc-avatar.jpg";
            passwordMessage.Text = "Đã khôi phục ảnh đại diện mặc định.";
            passwordMessage.Visible = true;
        }
    }
}
