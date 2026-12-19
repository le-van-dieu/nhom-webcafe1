<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="N9_QLCAFE.Login" %>
<!DOCTYPE html>
<html lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Đăng nhập · Mộc Café</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link href="Content/bootstrap.min.css" rel="stylesheet" />
    <link href="Content/site.css?v=moc2026" rel="stylesheet" />
    <style>
        body.moc-login-bg {
            background: linear-gradient(135deg, #214e39 0%, #2d6a4f 55%, #40916c 100%);
        }
    </style>
</head>
<body class="moc-login-bg">
    <main class="min-vh-100 d-flex align-items-center justify-content-center p-3">
        <form id="form1" runat="server" class="bg-white rounded-4 shadow-lg p-4 p-sm-5 w-100" style="max-width: 420px; border: 1px solid #e5ece7;">
            <% if (N9_QLCAFE.CafeDemo.Enabled) { %>
            <div class="alert alert-info small">Bản thử trên máy · Đăng nhập <b>admin</b> với mật khẩu <b>admin</b>. Thanh toán QR được mô phỏng.</div>
            <% } %>
            <div class="d-flex align-items-center gap-3 mb-4">
                <div class="rounded-3 p-1" style="background: #2d6a4f; width: 48px; height: 48px;">
                    <img src="Content/moc-logo-v2.svg" width="40" height="40" alt="Mộc Café" />
                </div>
                <div>
                    <h1 class="h4 fw-bold mb-0" style="color: #1c3d2d;">Mộc Café</h1>
                    <span class="text-muted small">Quản lý quán cà phê</span>
                </div>
            </div>
            <asp:Label ID="loginError" runat="server" CssClass="alert alert-danger d-block" Visible="false" role="alert" />
            <asp:Label runat="server" AssociatedControlID="username" CssClass="form-label small fw-semibold" Text="Tên đăng nhập" />
            <asp:TextBox ID="username" runat="server" CssClass="form-control mb-3 rounded-3" MaxLength="50" autocomplete="username" required="required" placeholder="Nhập tên đăng nhập..." />
            <asp:Label runat="server" AssociatedControlID="password" CssClass="form-label small fw-semibold" Text="Mật khẩu" />
            <asp:TextBox ID="password" runat="server" CssClass="form-control mb-4 rounded-3" TextMode="Password" autocomplete="current-password" required="required" placeholder="Nhập mật khẩu..." />
            <asp:Panel runat="server" ID="changePanel" Visible="false">
                <label for="nextPassword" class="form-label">Mật khẩu mới · Tối thiểu 12 ký tự</label>
                <input id="nextPassword" type="password" name="nextPassword" class="form-control mb-2" autocomplete="new-password" required minlength="12" maxlength="256" />
                <label for="repeatPassword" class="form-label">Nhập lại mật khẩu mới</label>
                <input id="repeatPassword" type="password" name="repeatPassword" class="form-control mb-3" autocomplete="new-password" required maxlength="256" />
            </asp:Panel>
            <asp:Button runat="server" CssClass="btn btn-primary w-100 py-2" Text="Đăng nhập" OnClick="SignIn" />
        </form>
    </main>
</body>
</html>
