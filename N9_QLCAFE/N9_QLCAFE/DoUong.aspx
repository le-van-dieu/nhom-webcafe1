
<%@ Page Title="Quản lý Đồ uống & menu" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="DoUong.aspx.cs" Inherits="N9_QLCAFE.DoUong" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">

    <!-- HERO BANNER (MOCKUP 5) -->
    <section class="moc-banner">
        <div class="moc-banner-text">
            <div class="moc-banner-kicker">Đồ uống &amp; Menu</div>
            <div class="moc-banner-title">Mộc Café 🌿</div>
            <p class="moc-banner-sub">Quản lý danh mục, đồ uống và menu bán hàng của quán</p>
        </div>
        <div class="moc-banner-art">
            <img src="Content/moc-banner-art.png" alt="" />
        </div>
    </section>

    <%
        var _duStats = N9_QLCAFE.CafeData.Query(@"SELECT
            COUNT(*) AS Tong,
            SUM(CASE WHEN TrangThaiKinhDoanh='ConHang' THEN 1 ELSE 0 END) AS DangBan,
            SUM(CASE WHEN TrangThaiKinhDoanh<>'ConHang' THEN 1 ELSE 0 END) AS NgungBan,
            (SELECT COUNT(*) FROM dbo.danhmuc) AS SoDanhMuc
            FROM dbo.douong");
        var _duRow = _duStats.Rows[0];
        var _duCats = N9_QLCAFE.CafeData.Query(@"SELECT dm.MaDanhMuc, dm.TenDanhMuc, COUNT(du.MaDoUong) AS SoMon
            FROM dbo.danhmuc dm LEFT JOIN dbo.douong du ON dm.MaDanhMuc = du.MaDanhMuc
            GROUP BY dm.MaDanhMuc, dm.TenDanhMuc ORDER BY dm.MaDanhMuc");
    %>
    <!-- 4 PASTEL KPI CARDS -->
    <div class="row g-3 mb-3">
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-mint">
                <div class="kpi-icon-box"><i class="bi bi-cup-hot"></i></div>
                <div>
                    <div class="kpi-label">Tổng số đồ uống</div>
                    <div class="kpi-value"><%: _duRow["Tong"] %></div>
                    <div class="kpi-sub">Trong thực đơn quán</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M18 22h28l-3 30a4 4 0 0 1-4 4H25a4 4 0 0 1-4-4l-3-30z" fill="#74c69d"/><rect x="15" y="16" width="34" height="6" rx="3" fill="#52b788"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-blue">
                <div class="kpi-icon-box"><i class="bi bi-layers"></i></div>
                <div>
                    <div class="kpi-label">Số danh mục</div>
                    <div class="kpi-value"><%: _duRow["SoDanhMuc"] %></div>
                    <div class="kpi-sub">Nhóm đồ uống</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M16 26h26v12a12 12 0 0 1-12 12h-2a12 12 0 0 1-12-12V26z" fill="#60a5fa"/><path d="M42 30h4a4 4 0 0 1 0 8h-4" stroke="#3b82f6" stroke-width="3"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-peach">
                <div class="kpi-icon-box"><i class="bi bi-star"></i></div>
                <div>
                    <div class="kpi-label">Đồ uống đang kinh doanh</div>
                    <div class="kpi-value"><%: _duRow["DangBan"] %></div>
                    <div class="kpi-sub">Sẵn sàng phục vụ</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M14 26h30v12a14 14 0 0 1-14 14h-2a14 14 0 0 1-14-14V26z" fill="#f87171"/><ellipse cx="29" cy="26" rx="15" ry="4" fill="#fca5a5"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-lavender">
                <div class="kpi-icon-box"><i class="bi bi-slash-circle"></i></div>
                <div>
                    <div class="kpi-label">Đồ uống ngừng kinh doanh</div>
                    <div class="kpi-value"><%: _duRow["NgungBan"] %></div>
                    <div class="kpi-sub">Tạm ẩn khỏi menu</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M20 20h24l-2.5 34h-19L20 20z" fill="#a78bfa"/><rect x="17" y="14" width="30" height="6" rx="2" fill="#8b5cf6"/></svg>
            </div>
        </div>
    </div>

    <asp:SqlDataSource ID="dsDanhMucQuanLy" runat="server"
        ConnectionString="<%$ ConnectionStrings:quanlyquancafeConnectionString %>"
        SelectCommand="
            SELECT
                dm.MaDanhMuc,
                dm.TenDanhMuc,
                COUNT(du.MaDoUong) AS SoMon
            FROM dbo.danhmuc dm
            LEFT JOIN dbo.douong du
                ON dm.MaDanhMuc = du.MaDanhMuc
            GROUP BY
                dm.MaDanhMuc,
                dm.TenDanhMuc
            ORDER BY dm.MaDanhMuc">
    </asp:SqlDataSource>

    <div class="moc-card p-3 mb-3">
        <!-- Card Header + Action Buttons -->
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
            <h5 class="fw-bold mb-0">Danh sách đồ uống trong menu</h5>
            <div class="d-flex flex-wrap align-items-center gap-2">
                <% if (CanManageMenu) { %>
                <button type="button" class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#modalDanhMuc" onclick="moThemDanhMuc();">
                    <i class="bi bi-folder-plus me-1"></i>Quản lý danh mục
                </button>
                <button type="button" class="btn btn-sm btn-primary" data-bs-toggle="modal" data-bs-target="#modalThemDoUong" onclick="moFormThemDoUong();">
                    <i class="bi bi-plus-lg me-1"></i>Thêm đồ uống
                </button>
                <% } %>
                <ul class="nav nav-pills gap-1 ms-1" role="tablist">
                    <li class="nav-item" role="presentation">
                        <button class="nav-link active py-1 px-2 rounded-pill small" data-bs-toggle="tab" data-bs-target="#tabBang" type="button" title="Dạng bảng">
                            <i class="bi bi-table"></i>
                        </button>
                    </li>
                    <li class="nav-item" role="presentation">
                        <button class="nav-link py-1 px-2 rounded-pill small" data-bs-toggle="tab" data-bs-target="#tabLuoiMenu" type="button" title="Dạng lưới Menu">
                            <i class="bi bi-grid-3x3-gap"></i> Menu
                        </button>
                    </li>
                </ul>
            </div>
        </div>

        <!-- Category Filter Pills -->
        <div class="filter-pills mb-3">
            <button type="button" class="filter-pill <%= (ddlDanhMucLoc.SelectedValue == "0" || string.IsNullOrEmpty(ddlDanhMucLoc.SelectedValue)) ? "active" : "" %>" onclick="chonDanhMucPill('0')">
                Tất cả (<%: _duRow["Tong"] %>)
            </button>
            <% foreach (System.Data.DataRow cat in _duCats.Rows) {
                string maCat = Convert.ToString(cat["MaDanhMuc"]);
            %>
            <button type="button" class="filter-pill <%= ddlDanhMucLoc.SelectedValue == maCat ? "active" : "" %>" onclick="chonDanhMucPill('<%: maCat %>')">
                <%: cat["TenDanhMuc"] %> (<%: cat["SoMon"] %>)
            </button>
            <% } %>
        </div>

        <!-- Search & Dropdown Row -->
        <div class="row g-2 align-items-center">
            <div class="col-12 col-md-5">
                <div class="input-group input-group-sm">
                    <span class="input-group-text bg-light text-muted border-end-0">
                        <i class="bi bi-search"></i>
                    </span>
                    <asp:TextBox ID="txtTimKiem" runat="server"
                        CssClass="form-control border-start-0"
                        placeholder="Tìm kiếm đồ uống (tên, mã món...)"
                        AutoPostBack="true"
                        onkeydown="if(event.keyCode==13){event.preventDefault();this.blur();return false;}">
                    </asp:TextBox>
                </div>
            </div>
            <div class="col-6 col-md-3">
                <asp:DropDownList ID="ddlDanhMucLoc" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" ClientIDMode="Static">
                </asp:DropDownList>
            </div>
            <div class="col-6 col-md-4">
                <asp:DropDownList ID="ddlTrangThaiLoc" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true">
                    <asp:ListItem Text="Tất cả trạng thái" Value="TatCa" />
                    <asp:ListItem Text="Đang kinh doanh" Value="ConHang" />
                    <asp:ListItem Text="Hết hàng tạm thời" Value="HetHang" />
                    <asp:ListItem Text="Ngừng kinh doanh" Value="NgungKinhDoanh" />
                </asp:DropDownList>
            </div>
        </div>
    </div>

    <script>
        function chonDanhMucPill(maDanhMuc) {
            var ddl = document.getElementById('ddlDanhMucLoc');
            if (ddl) {
                ddl.value = maDanhMuc;
                ddl.dispatchEvent(new Event('change'));
            }
        }
    </script>

    <asp:HiddenField ID="hfTabDangMo" runat="server"
        ClientIDMode="Static" Value="#tabBang" />

    <div class="tab-content">

        <div class="tab-pane fade show active" id="tabBang" role="tabpanel">
            <div class="card-custom">

                <asp:SqlDataSource ID="dsDoUong" runat="server"
                    ConnectionString="<%$ ConnectionStrings:quanlyquancafeConnectionString %>"
                    SelectCommand="
                        SELECT
                            du.MaDoUong,
                            du.TenDoUong,
                            du.GiaBanHienTai,
                            du.HinhAnh,
                            du.MoTa,
                            du.TrangThaiKinhDoanh,
                            dm.TenDanhMuc,

                            CASE
                                WHEN du.TrangThaiKinhDoanh = 'ConHang'
                                    THEN N'Còn hàng'
                                WHEN du.TrangThaiKinhDoanh IN ('HetHang', N'Hết hàng tạm thời')
                                    THEN N'Hết hàng tạm thời'
                                WHEN du.TrangThaiKinhDoanh IN ('NgungKinhDoanh', N'Ngừng kinh doanh')
                                    THEN N'Ngừng kinh doanh'
                                ELSE du.TrangThaiKinhDoanh
                            END AS TrangThaiHienThi,

                            CASE
                                WHEN du.TrangThaiKinhDoanh = 'ConHang'
                                    THEN 'badge badge-soft-success'
                                ELSE 'badge badge-soft-blue'
                            END AS TrangThaiCss

                        FROM dbo.douong du
                        INNER JOIN dbo.danhmuc dm
                            ON du.MaDanhMuc = dm.MaDanhMuc

                        WHERE
                            (
                                LEN(LTRIM(RTRIM(ISNULL(@TuKhoa, N'')))) = 0
                                OR du.MaDoUong LIKE N'%' + LTRIM(RTRIM(ISNULL(@TuKhoa, N''))) + N'%'
                                OR du.TenDoUong LIKE N'%' + LTRIM(RTRIM(ISNULL(@TuKhoa, N''))) + N'%'
                            )
                            AND
                            (
                                @MaDanhMuc = 0
                                OR du.MaDanhMuc = @MaDanhMuc
                            )
                            AND
                            (
                                @TrangThai = 'TatCa'
                                OR (@TrangThai = 'ConHang' AND du.TrangThaiKinhDoanh = 'ConHang')
                                OR (@TrangThai = 'HetHang' AND du.TrangThaiKinhDoanh IN ('HetHang', N'Hết hàng tạm thời'))
                                OR (@TrangThai = 'NgungKinhDoanh' AND du.TrangThaiKinhDoanh IN ('NgungKinhDoanh', N'Ngừng kinh doanh'))
                            )

                        ORDER BY du.MaDoUong">

                    <SelectParameters>
                        <asp:ControlParameter Name="TuKhoa"
                            ControlID="txtTimKiem"
                            PropertyName="Text"
                            Type="String"
                            ConvertEmptyStringToNull="false"
                            DefaultValue="" />

                        <asp:ControlParameter Name="MaDanhMuc"
                            ControlID="ddlDanhMucLoc"
                            PropertyName="SelectedValue"
                            Type="Int32"
                            DefaultValue="0" />

                        <asp:ControlParameter Name="TrangThai"
                            ControlID="ddlTrangThaiLoc"
                            PropertyName="SelectedValue"
                            Type="String"
                            DefaultValue="TatCa" />
                    </SelectParameters>
                </asp:SqlDataSource>

                <asp:SqlDataSource ID="dsTongDoUong" runat="server"
                    ConnectionString="<%$ ConnectionStrings:quanlyquancafeConnectionString %>"
                    SelectCommand="SELECT COUNT(*) AS TongSo FROM dbo.douong">
                </asp:SqlDataSource>

                <div class="table-responsive">
                    <table class="table table-cafe mb-0">
                        <thead>
                            <tr>
                                <th>Mã</th>
                                <th>Hình ảnh</th>
                                <th>Tên đồ uống</th>
                                <th>Danh mục</th>
                                <th>Giá bán</th>
                                <th>Trạng thái</th>
                                <th class="text-end">Thao tác</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rpDoUong" runat="server"
                                DataSourceID="dsDoUong"
                                OnItemCommand="rpDoUong_ItemCommand">
                                <ItemTemplate>
                                    <tr>
                                        <td class="fw-semibold text-muted small">
                                            <%# Eval("MaDoUong") %>
                                        </td>

                                        <td>
                                            <img src='<%# ResolveUrl("~/HinhAnh/") + Eval("HinhAnh") %>'
                                                alt='<%# Eval("TenDoUong") %>'
                                                style="width:44px;height:44px;object-fit:cover;border-radius:10px;border:1px solid #e5ece7;"
                                                onerror="this.style.display='none';this.nextElementSibling.style.display='inline';" />

                                            <span class="small text-muted" style="display:none;">
                                                <%# Eval("HinhAnh") %>
                                            </span>
                                        </td>

                                        <td>
                                            <div class="fw-bold text-dark">
                                                <%# Eval("TenDoUong") %>
                                            </div>
                                            <small class="text-muted">
                                                <%# Eval("MoTa") %>
                                            </small>
                                        </td>

                                        <td>
                                            <span class="status-pill status-muted"><%# Eval("TenDanhMuc") %></span>
                                        </td>

                                        <td class="fw-bold text-dark">
                                            <%# Eval("GiaBanHienTai", "{0:N0}") %> đ
                                        </td>

                                        <td>
                                            <span class='<%# Eval("TrangThaiKinhDoanh").ToString() == "ConHang" ? "status-pill status-success" : "status-pill status-danger" %>'>
                                                ● <%# Eval("TrangThaiHienThi") %>
                                            </span>
                                        </td>

                                        <td class="text-end text-nowrap">
                                            <asp:LinkButton ID="btnSua" runat="server" Visible="<%# CanManageMenu %>"
                                                CssClass="btn btn-sm btn-outline-primary me-1"
                                                CommandName="Sua"
                                                CommandArgument='<%# Eval("MaDoUong") %>'
                                                CausesValidation="false" title="Chỉnh sửa">
                                                <i class="bi bi-pencil"></i>
                                            </asp:LinkButton>

                                            <asp:LinkButton ID="btnXoa" runat="server" Visible="<%# CanManageMenu %>"
                                                CssClass="btn btn-sm btn-outline-danger"
                                                CommandName="Xoa"
                                                CommandArgument='<%# Eval("MaDoUong") %>'
                                                CausesValidation="false" title="Xóa"
                                                OnClientClick="return confirm('Bạn có chắc chắn muốn xóa đồ uống này? Nếu đồ uống đã có giao dịch, hệ thống sẽ chuyển sang Ngừng kinh doanh.');">
                                                <i class="bi bi-trash"></i>
                                            </asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                </div>
                <div class="px-3 py-2 border-top d-flex justify-content-between align-items-center small text-muted">
                    <asp:Repeater ID="rpTongDoUong" runat="server" DataSourceID="dsTongDoUong">
                        <ItemTemplate>
                            <span>Hiển thị tất cả <strong><%# Eval("TongSo") %></strong> đồ uống trong menu</span>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>
            </div>
        </div>

        <div class="tab-pane fade" id="tabLuoiMenu" role="tabpanel">

            <asp:SqlDataSource ID="dsMenuConHang" runat="server"
                ConnectionString="<%$ ConnectionStrings:quanlyquancafeConnectionString %>"
                SelectCommand="
                    SELECT
                        du.MaDoUong,
                        du.TenDoUong,
                        du.GiaBanHienTai,
                        du.HinhAnh,
                        du.MoTa,
                        dm.TenDanhMuc
                    FROM dbo.douong du
                    INNER JOIN dbo.danhmuc dm
                        ON du.MaDanhMuc = dm.MaDanhMuc
                    WHERE
                        du.TrangThaiKinhDoanh = 'ConHang'
                        AND
                        (
                            LEN(LTRIM(RTRIM(ISNULL(@TuKhoa, N'')))) = 0
                            OR du.MaDoUong LIKE N'%' + LTRIM(RTRIM(ISNULL(@TuKhoa, N''))) + N'%'
                            OR du.TenDoUong LIKE N'%' + LTRIM(RTRIM(ISNULL(@TuKhoa, N''))) + N'%'
                        )
                        AND
                        (
                            @MaDanhMuc = 0
                            OR du.MaDanhMuc = @MaDanhMuc
                        )
                    ORDER BY du.MaDoUong">

                <SelectParameters>
                    <asp:ControlParameter Name="TuKhoa"
                        ControlID="txtTimKiem"
                        PropertyName="Text"
                        Type="String"
                        ConvertEmptyStringToNull="false"
                        DefaultValue="" />

                    <asp:ControlParameter Name="MaDanhMuc"
                        ControlID="ddlDanhMucLoc"
                        PropertyName="SelectedValue"
                        Type="Int32"
                        DefaultValue="0" />
                </SelectParameters>
            </asp:SqlDataSource>

            <div class="card-custom p-3">
                <asp:ListView ID="lvMenuConHang" runat="server"
                    DataSourceID="dsMenuConHang">

                    <LayoutTemplate>
                        <div class="row g-3">
                            <asp:PlaceHolder ID="itemPlaceholder" runat="server" />
                        </div>
                    </LayoutTemplate>

                    <ItemTemplate>
                        <div class="col-12 col-sm-6 col-lg-4">
                            <div class="card h-100 border-0 shadow-sm">

                                <img src='<%# ResolveUrl("~/HinhAnh/") + Eval("HinhAnh") %>'
                                    alt='<%# Eval("TenDoUong") %>'
                                    style="width:100%;height:180px;object-fit:cover;"
                                    onerror="this.style.display='none';this.nextElementSibling.style.display='flex';" />

                                <div class="bg-light text-muted align-items-center justify-content-center"
                                    style="height:180px;display:none;">
                                    <i class="bi bi-cup-hot fs-1"></i>
                                </div>

                                <div class="card-body">
                                    <div class="d-flex justify-content-between align-items-start mb-2">
                                        <span class="badge badge-soft-blue">
                                            <%# Eval("MaDoUong") %>
                                        </span>
                                        <span class="badge badge-soft-success">Còn hàng</span>
                                    </div>

                                    <h6 class="fw-bold text-dark mb-2">
                                        <%# Eval("TenDoUong") %>
                                    </h6>

                                    <div class="small text-muted mb-2">
                                        <i class="bi bi-folder2 me-1"></i>
                                        <%# Eval("TenDanhMuc") %>
                                    </div>

                                    <p class="small text-muted mb-3">
                                        <%# Eval("MoTa") %>
                                    </p>

                                    <div class="d-flex justify-content-between align-items-center border-top pt-3">
                                        <span class="small text-muted">Giá bán</span>
                                        <span class="fw-bold text-primary fs-5">
                                            <%# Eval("GiaBanHienTai", "{0:N0}") %> đ
                                        </span>
                                    </div>
                                </div>
                            </div>
                        </div>
                    </ItemTemplate>

                    <EmptyDataTemplate>
                        <div class="p-5 text-center text-muted">
                            <i class="bi bi-cup-straw fs-1 d-block text-secondary mb-2 opacity-50"></i>
                            <div class="fw-semibold">Chưa có đồ uống nào còn hàng</div>
                            <small>Các món có trạng thái Còn hàng sẽ hiển thị tại đây.</small>
                        </div>
                    </EmptyDataTemplate>
                </asp:ListView>
            </div>
        </div>
    </div>

    <div class="modal fade" id="modalThemDoUong" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">

                <div class="modal-header bg-white border-bottom py-3 px-4">
                    <h6 class="modal-title fw-bold text-dark">
                        <i class="bi bi-pencil-square me-2 text-primary"></i>Thông tin đồ uống
                    </h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body p-4">
                    <asp:HiddenField ID="hfCheDo" runat="server"
                        ClientIDMode="Static" Value="Them" />

                    <div class="row g-3 align-items-start">
                        <div class="col-md-4">
                            <div class="position-relative rounded-4 overflow-hidden border bg-light d-flex align-items-center justify-content-center" style="aspect-ratio:1/1;">
                                <img id="imgDrinkPreview" src="Content/moc-logo-v2.svg" alt="Preview" style="width:100%;height:100%;object-fit:cover;" />
                                <label for="<%= fuHinhAnh.ClientID %>" class="btn btn-sm btn-light rounded-circle shadow-sm position-absolute" style="bottom:10px;right:10px;width:34px;height:34px;display:flex;align-items:center;justify-content:center;cursor:pointer;" title="Chọn ảnh đồ uống">
                                    <i class="bi bi-camera text-dark"></i>
                                </label>
                            </div>
                            <div class="mt-2">
                                <asp:FileUpload ID="fuHinhAnh" runat="server" CssClass="form-control form-control-sm" onchange="previewDrinkImg(this)" />
                            </div>
                        </div>

                        <div class="col-md-8">
                            <div class="row g-2">
                                <div class="col-sm-4">
                                    <label class="form-label small fw-semibold">Mã đồ uống <span class="text-danger">*</span></label>
                                    <asp:TextBox ID="txtMaDoUong" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" placeholder="VD: DU001" />
                                </div>
                                <div class="col-sm-8">
                                    <label class="form-label small fw-semibold">Tên đồ uống <span class="text-danger">*</span></label>
                                    <asp:TextBox ID="txtTenDoUong" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" placeholder="Nhập tên đồ uống..." />
                                </div>
                                <div class="col-sm-6">
                                    <label class="form-label small fw-semibold">Danh mục <span class="text-danger">*</span></label>
                                    <asp:DropDownList ID="ddlDanhMucForm" runat="server" CssClass="form-select form-select-sm"></asp:DropDownList>
                                </div>
                                <div class="col-sm-6">
                                    <label class="form-label small fw-semibold">Giá bán <span class="text-danger">*</span></label>
                                    <div class="input-group input-group-sm">
                                        <asp:TextBox ID="txtGiaBan" runat="server" ClientIDMode="Static" CssClass="form-control" TextMode="Number" placeholder="VD: 45000" />
                                        <span class="input-group-text">đ</span>
                                    </div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label small fw-semibold">Mô tả</label>
                                    <asp:TextBox ID="txtMoTa" runat="server" ClientIDMode="Static" CssClass="form-control form-control-sm" TextMode="MultiLine" Rows="2" MaxLength="200" placeholder="Nhập mô tả hương vị..." oninput="updateDescCount(this)" />
                                    <div class="text-end text-muted" style="font-size:0.7rem;"><span id="descCount">0</span>/200</div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label small fw-semibold">Trạng thái kinh doanh <span class="text-danger">*</span></label>
                                    <asp:DropDownList ID="ddlTrangThaiForm" runat="server" ClientIDMode="Static" CssClass="form-select form-select-sm">
                                        <asp:ListItem Text="Đang kinh doanh — Hiển thị trong menu và cho phép đặt món" Value="ConHang" />
                                        <asp:ListItem Text="Hết hàng tạm thời" Value="HetHang" />
                                        <asp:ListItem Text="Ngừng kinh doanh — Ẩn khỏi menu, tạm dừng nhận đặt món" Value="NgungKinhDoanh" />
                                    </asp:DropDownList>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="modal-footer bg-white border-top px-4 py-3">
                    <button type="button" class="btn btn-sm btn-outline-secondary px-4" data-bs-dismiss="modal">Hủy</button>
                    <asp:LinkButton ID="btnLuuDoUong" runat="server" CssClass="btn btn-sm btn-primary px-4" OnClick="btnLuuDoUong_Click" CausesValidation="false">
                        <i class="bi bi-save me-1"></i>Lưu
                    </asp:LinkButton>
                </div>

            </div>
        </div>
    </div>
    <script>
        function previewDrinkImg(input) {
            if (input.files && input.files[0]) {
                var reader = new FileReader();
                reader.onload = function (e) { document.getElementById('imgDrinkPreview').src = e.target.result; };
                reader.readAsDataURL(input.files[0]);
            }
        }
        function updateDescCount(el) {
            var c = document.getElementById('descCount');
            if (c) c.textContent = (el.value || '').length;
        }
    </script>

    <div class="modal fade" id="modalDanhMuc" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow">

                <div class="modal-header bg-primary text-white">
                    <h6 class="modal-title fw-bold">
                        <i class="bi bi-folder2-open me-2"></i>
                        Quản lý Danh mục Đồ uống
                    </h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>

                <div class="modal-body p-4">
                    <asp:HiddenField ID="hfMaDanhMuc" runat="server"
                        ClientIDMode="Static" />

                    <div class="input-group mb-3">
                        <asp:TextBox ID="txtTenDanhMuc" runat="server"
                            ClientIDMode="Static"
                            CssClass="form-control"
                            MaxLength="100"
                            placeholder="Nhập tên danh mục...">
                        </asp:TextBox>

                        <asp:Button ID="btnLuuDanhMuc" runat="server"
                            ClientIDMode="Static"
                            Text="Thêm"
                            CssClass="btn btn-cafe-primary"
                            OnClick="btnLuuDanhMuc_Click"
                            CausesValidation="false" />
                    </div>

                    <table class="table table-sm table-cafe border">
                        <thead>
                            <tr>
                                <th>Mã DM</th>
                                <th>Tên danh mục</th>
                                <th class="text-center">Số món</th>
                                <th class="text-end">Xử lý</th>
                            </tr>
                        </thead>

                        <tbody>
                            <asp:Repeater ID="rpDanhMuc" runat="server"
                                DataSourceID="dsDanhMucQuanLy"
                                OnItemCommand="rpDanhMuc_ItemCommand">
                                <ItemTemplate>
                                    <tr>
                                        <td class="fw-semibold">
                                            <%# Eval("MaDanhMuc") %>
                                        </td>

                                        <td><%# Eval("TenDanhMuc") %></td>

                                        <td class="text-center">
                                            <span class="badge badge-soft-blue">
                                                <%# Eval("SoMon") %>
                                            </span>
                                        </td>

                                        <td class="text-end text-nowrap">
                                            <asp:LinkButton ID="btnSuaDanhMuc" runat="server"
                                                CssClass="btn btn-sm btn-cafe-outline me-1"
                                                CommandName="SuaDanhMuc"
                                                CommandArgument='<%# Eval("MaDanhMuc") %>'
                                                CausesValidation="false">
                                                <i class="bi bi-pencil-square"></i>
                                            </asp:LinkButton>

                                            <asp:LinkButton ID="btnXoaDanhMuc" runat="server"
                                                CssClass="btn btn-sm btn-outline-danger"
                                                CommandName="XoaDanhMuc"
                                                CommandArgument='<%# Eval("MaDanhMuc") %>'
                                                CausesValidation="false"
                                                OnClientClick="return confirm('Bạn có chắc chắn muốn xóa danh mục này? Danh mục có đồ uống sẽ không thể xóa.');">
                                                <i class="bi bi-trash"></i>
                                            </asp:LinkButton>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>

                    <small class="text-muted">
                        Nhấn biểu tượng bút để chỉnh sửa tên danh mục.
                        Chỉ có thể xóa danh mục chưa có đồ uống.
                    </small>
                </div>
            </div>
        </div>
    </div>

    <script type="text/javascript">

        document.addEventListener("shown.bs.tab", function (e) {
            var target = e.target.getAttribute("data-bs-target");

            if (target) {
                document.getElementById("hfTabDangMo").value = target;
                capNhatBoLocTheoTab(target);
            }
        });

        window.addEventListener("load", function () {
            var hidden = document.getElementById("hfTabDangMo");

            if (hidden) {
                var tabId = hidden.value || "#tabBang";
                capNhatBoLocTheoTab(tabId);

                var tabButton = document.querySelector(
                    '[data-bs-toggle="tab"][data-bs-target="' + tabId + '"]'
                );

                if (tabButton && window.bootstrap) {
                    bootstrap.Tab.getOrCreateInstance(tabButton).show();
                }
            }
        });

        function capNhatBoLocTheoTab(tabId) {
            var ddl = document.getElementById('<%= ddlTrangThaiLoc.ClientID %>');

            if (ddl) {
                ddl.disabled = (tabId === "#tabLuoiMenu");

                ddl.title = ddl.disabled
                    ? "Bộ lọc trạng thái chỉ hoạt động trong danh sách đồ uống"
                    : "";
            }
        }

        function moFormThemDoUong() {
            document.getElementById("hfCheDo").value = "Them";
            document.getElementById("txtMaDoUong").value = "";
            document.getElementById("txtTenDoUong").value = "";
            document.getElementById("txtGiaBan").value = "";
            document.getElementById("txtMoTa").value = "";
            document.getElementById("txtMaDoUong").readOnly = false;
            document.getElementById("ddlTrangThaiForm").value = "ConHang";
        }

        function moThemDanhMuc() {
            document.getElementById("hfMaDanhMuc").value = "";
            document.getElementById("txtTenDanhMuc").value = "";
            document.getElementById("btnLuuDanhMuc").value = "Thêm";
        }

    </script>

</asp:Content>
