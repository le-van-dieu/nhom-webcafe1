using System;
using System.Web.Security;
using System.Web.UI;
using static N9_QLCAFE.CafeData;

namespace N9_QLCAFE
{
    public partial class Login : Page
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            if (Session["loginNonce"] == null) Session["loginNonce"] = Guid.NewGuid().ToString("N");
            Page.ViewStateUserKey = (string)Session["loginNonce"];
            Response.Cache.SetNoStore();
        }

        private void ErrorText(string text)
        {
            loginError.Visible = true;
            loginError.Text = text;
        }

        protected void SignIn(object sender, EventArgs e)
        {
            string name = username.Text.Trim();
            if (!CafeLog.Allow("login:" + Request.UserHostAddress, 30, 5) ||
                !CafeLog.Allow("user:" + name.ToLowerInvariant(), 10, 5))
            {
                ErrorText("Thử quá nhiều lần. Vui lòng chờ 5 phút.");
                return;
            }
            var account = Query(@"SELECT t.MatKhauHash,t.VaiTro,t.DoiMatKhau
                FROM taikhoan t JOIN nhanvien n ON n.MaNhanVien=t.MaNhanVien
                WHERE t.TenDangNhap=@name AND t.TrangThaiKhoa=0 AND n.TrangThaiLamViec=N'DangLamViec'",Arg("@name",name));
            if (account.Rows.Count!=1 || !VerifyPassword(password.Text, (string)account.Rows[0]["MatKhauHash"]))
            {
                ErrorText("Sai tài khoản, mật khẩu hoặc tài khoản đang bị khóa.");
                return;
            }
            var row = account.Rows[0];
            string old = (string)row["MatKhauHash"];
            bool change = (bool)row["DoiMatKhau"];
            if (change && !Request.IsLocal && (password.Text.Length<12 || !old.StartsWith("pbkdf2v2$",StringComparison.Ordinal)))
            {
                ErrorText("Tài khoản mẫu cần được thiết lập trực tiếp trên máy chủ hoặc đặt lại bởi quản trị viên.");
                return;
            }
            string next = Request.Form["nextPassword"] ?? "";
            if (change && (!changePanel.Visible || next.Length<12 || next.Length>256 ||
                next==password.Text || string.IsNullOrWhiteSpace(next) || next!=Request.Form["repeatPassword"]))
            {
                changePanel.Visible=true;
                ErrorText("Lần đầu đăng nhập, hãy nhập lại mật khẩu hiện tại và đặt mật khẩu mới khác mật khẩu cũ, từ 12 ký tự.");
                return;
            }
            if (change || !old.StartsWith("pbkdf2v2$",StringComparison.Ordinal))
            {
                if (Execute(@"UPDATE taikhoan SET MatKhauHash=@new,DoiMatKhau=0
                    WHERE TenDangNhap=@name AND MatKhauHash=@old AND TrangThaiKhoa=0",
                    Arg("@new",HashPassword(change?next:password.Text)),Arg("@old",old),Arg("@name",name))!=1)
                { ErrorText("Tài khoản vừa thay đổi. Hãy đăng nhập lại."); return; }
            }
            Execute("INSERT NhatKy(Nguoi,TacVu,ChiTiet) VALUES(@name,N'Đăng nhập',N'Thành công')",Arg("@name",name));
            Session.Clear();
            Session.Abandon();
            FormsAuthentication.SetAuthCookie(name, false);
            Response.Redirect(SiteMaster.HomeFor((string)row["VaiTro"]));
        }
    }
}
