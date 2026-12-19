<%@ Page Title="Quản lý Bàn & Đặt bàn" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="BanVaDatBan.aspx.cs" Inherits="N9_QLCAFE.BanVaDatBan" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
    <style>
        .zone-wrapper {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--moc-border);
            margin-bottom: 1.25rem;
            box-shadow: var(--shadow-sm);
            overflow: hidden;
        }
        .zone-header-pro {
            background: #f8fbf9;
            border-bottom: 1px solid var(--moc-border);
            padding: 0.9rem 1.25rem;
        }
        .table-item-card {
            border-radius: 14px;
            border: 1.5px solid var(--moc-border);
            background: #ffffff;
            padding: 0.9rem;
            position: relative;
            transition: all 0.18s ease;
            overflow: hidden;
        }
        .table-item-card:hover {
            transform: translateY(-2px);
            box-shadow: var(--shadow-md);
        }
        .table-state-empty { background: #f3fbf5; border-color: #cde8d6; }
        .table-state-occupied { background: #f2f7fe; border-color: #c5dcf9; }
        .table-state-reserved { background: #fef5f5; border-color: #f8cfd2; }

        .badge-soft-empty { background: #dff5e7; color: #1e6b43; }
        .badge-soft-occupied { background: #e1effe; color: #1e5bb8; }
        .badge-soft-reserved { background: #fee2e2; color: #b91c1c; }

        .filter-container {
            background: #ffffff;
            border-radius: 16px;
            border: 1px solid var(--moc-border);
            padding: 0.75rem 1.15rem;
        }
        .nav-pills .nav-link.active {
            background-color: var(--moc-green) !important;
            color: #ffffff !important;
        }
    </style>
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <% bool isDatBanTab = (Request.QueryString["tab"] ?? "") == "datban"; %>

    <!-- THÔNG BÁO HỆ THỐNG -->
    <asp:Panel ID="pnlThongBao" runat="server" Visible="false" CssClass="alert alert-info alert-dismissible fade show" role="alert">
        <asp:Label ID="lblThongBao" runat="server"></asp:Label>
        <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
    </asp:Panel>

    <!-- HERO BANNER (MOCKUP 3 & 4) -->
    <section class="moc-banner">
        <div class="moc-banner-text">
            <% if (isDatBanTab) { %>
                <div class="moc-banner-kicker">Đặt bàn tại</div>
                <div class="moc-banner-title">Mộc Café 🌿</div>
                <p class="moc-banner-sub">Quản lý đặt bàn, theo dõi lịch và phục vụ khách chu đáo</p>
            <% } else { %>
                <div class="moc-banner-title">Quản lý bàn 🌿</div>
                <p class="moc-banner-sub">Theo dõi trạng thái bàn, tạo đơn và tối ưu phục vụ tại quán</p>
            <% } %>
        </div>
        <div class="moc-banner-art">
            <img src="Content/moc-banner-art.png" alt="" />
        </div>
    </section>

    <!-- 4 PASTEL KPI CARDS -->
    <div class="row g-3 mb-3">
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-mint">
                <div class="kpi-icon-box"><i class="bi bi-grid-1x2"></i></div>
                <div>
                    <div class="kpi-label"><%: isDatBanTab ? "Tổng đặt bàn hôm nay" : "Tổng số bàn" %></div>
                    <div class="kpi-value"><asp:Literal ID="litTongBan" runat="server">0</asp:Literal> <%: isDatBanTab ? "lượt" : "bàn" %></div>
                    <div class="kpi-sub"><asp:Literal ID="litTongKhuVuc" runat="server">0</asp:Literal> khu vực phục vụ</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><rect x="14" y="22" width="36" height="6" rx="3" fill="#52b788"/><path d="M22 28v20M42 28v20M16 48h12M36 48h12" stroke="#2d6a4f" stroke-width="3" stroke-linecap="round"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-mint">
                <div class="kpi-icon-box"><i class="bi bi-check-circle"></i></div>
                <div>
                    <div class="kpi-label">Bàn trống</div>
                    <div class="kpi-value"><asp:Literal ID="litBanTrong" runat="server">0</asp:Literal> bàn</div>
                    <div class="kpi-sub">Sẵn sàng đón khách</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M20 18h24v14H20z" fill="#74c69d"/><path d="M18 32h28v4H18zM22 36v14M42 36v14" stroke="#2d6a4f" stroke-width="3" stroke-linecap="round"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-blue">
                <div class="kpi-icon-box"><i class="bi bi-people"></i></div>
                <div>
                    <div class="kpi-label">Bàn đang sử dụng</div>
                    <div class="kpi-value"><asp:Literal ID="litBanDangDung" runat="server">0</asp:Literal> bàn</div>
                    <div class="kpi-sub">Đang phục vụ tại quán</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M16 26h26v12a12 12 0 0 1-12 12h-2a12 12 0 0 1-12-12V26z" fill="#60a5fa"/><path d="M42 30h4a4 4 0 0 1 0 8h-4" stroke="#3b82f6" stroke-width="3"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-peach">
                <div class="kpi-icon-box"><i class="bi bi-calendar-check"></i></div>
                <div>
                    <div class="kpi-label"><%: isDatBanTab ? "Lịch hẹn hôm nay" : "Bàn đã đặt trước" %></div>
                    <div class="kpi-value"><asp:Literal ID="litLichDatHomNay" runat="server">0</asp:Literal> <%: isDatBanTab ? "lịch" : "bàn" %></div>
                    <div class="kpi-sub">Theo dõi đặt chỗ</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><rect x="14" y="18" width="36" height="32" rx="5" fill="#fca5a5"/><path d="M14 27h36" stroke="#ef4444" stroke-width="3"/><path d="M24 14v8M40 14v8" stroke="#dc2626" stroke-width="3" stroke-linecap="round"/></svg>
            </div>
        </div>
    </div>

    <!-- THANH TÁC VỤ & BỘ LỌC -->
    <div class="filter-container mb-3 shadow-sm">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
            <ul class="nav nav-pills gap-2" role="tablist">
                <li class="nav-item" role="presentation">
                    <button class="nav-link <%= !isDatBanTab ? "active" : "text-secondary" %> rounded-pill px-3 py-1 fw-semibold" data-bs-toggle="tab" data-bs-target="#tabSoDoBan" type="button">
                        <i class="bi bi-diagram-3-fill me-1"></i> Sơ đồ bàn
                    </button>
                </li>
                <li class="nav-item" role="presentation">
                    <button class="nav-link <%= isDatBanTab ? "active" : "text-secondary" %> rounded-pill px-3 py-1 fw-semibold" data-bs-toggle="tab" data-bs-target="#tabLichDatBan" type="button">
                        <i class="bi bi-calendar2-week-fill me-1"></i> Lịch đặt bàn
                    </button>
                </li>
            </ul>

            <div class="d-flex flex-wrap gap-2">
                <button type="button" class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#modalKhuVuc" <%: CanEditTables ? "" : "hidden" %>>
                    <i class="bi bi-layers me-1"></i>Khu vực
                </button>
                <button type="button" class="btn btn-sm btn-outline-primary" data-bs-toggle="modal" data-bs-target="#modalChuyenBan">
                    <i class="bi bi-arrow-left-right me-1"></i>Chuyển bàn
                </button>
                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-primary" OnClick="NewTable" ID="newTableLink">
                    <i class="bi bi-plus-square me-1"></i>Thêm bàn
                </asp:LinkButton>
                <asp:LinkButton runat="server" CssClass="btn btn-sm btn-primary" OnClick="NewReservation">
                    <i class="bi bi-calendar-plus me-1"></i>Tạo đặt bàn mới
                </asp:LinkButton>
            </div>
        </div>
        <div class="d-flex flex-wrap align-items-center justify-content-end gap-2 border-top pt-2">
                <div class="input-group" style="width: 220px;">
                    <span class="input-group-text bg-light border-end-0 text-muted"><i class="bi bi-search"></i></span>
                    <asp:TextBox ID="txtTimKiem" runat="server" CssClass="form-control form-control-sm border-start-0" placeholder="Tìm tên hoặc mã bàn..."></asp:TextBox>
                </div>
                <asp:DropDownList ID="ddlLocKhuVuc" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged" style="width: 165px;">
                </asp:DropDownList>
                <asp:DropDownList ID="ddlLocTrangThai" runat="server" CssClass="form-select form-select-sm" AutoPostBack="true" OnSelectedIndexChanged="ddlLoc_SelectedIndexChanged" style="width: 155px;">
                    <asp:ListItem Value="">Tất cả trạng thái</asp:ListItem>
                    <asp:ListItem Value="Trong">Trống</asp:ListItem>
                    <asp:ListItem Value="DangPhucVu">Đang phục vụ</asp:ListItem>
                    <asp:ListItem Value="DaDat">Đã đặt trước</asp:ListItem>
                </asp:DropDownList>
                <asp:Button ID="btnTimKiem" runat="server" Text="Lọc" CssClass="btn btn-sm btn-outline-primary" OnClick="btnTimKiem_Click" />
        </div>
    </div>

    <!-- TABS NỘI DUNG -->
    <div class="tab-content">
        
        <!-- TAB 1: SƠ ĐỒ BÀN 2 CỘT (MOCKUP 3) -->
        <div class="tab-pane fade <%= !isDatBanTab ? "show active" : "" %>" id="tabSoDoBan" role="tabpanel">
            <div class="row g-3">
                <div class="col-xl-8">
                    <asp:Repeater ID="rptKhuVuc" runat="server" OnItemDataBound="rptKhuVuc_ItemDataBound">
                        <ItemTemplate>
                            <div class="zone-wrapper">
                                <!-- HEADER KHU VỰC CÓ BADGE TÓM TẮT -->
                                <div class="zone-header-pro d-flex flex-wrap justify-content-between align-items-center gap-2">
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="p-2 rounded-3" style="background:#e9f6ed;color:#2d6a4f;"><i class="bi bi-geo-alt-fill"></i></span>
                                        <div>
                                            <h6 class="fw-bold mb-0 text-dark"><%# Eval("TenKhuVuc") %> (<%# Eval("TongSoBan") %> bàn)</h6>
                                            <small class="text-muted"><%# Eval("GhiChu") %></small>
                                        </div>
                                    </div>
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="badge badge-soft-empty px-2 py-1"><%# Eval("SoBanTrong") %> Trống</span>
                                        <span class="badge badge-soft-occupied px-2 py-1"><%# Eval("SoBanDangDung") %> Đang dùng</span>
                                        <span class="badge badge-soft-reserved px-2 py-1"><%# Eval("SoBanDaDat") %> Đặt trước</span>
                                    </div>
                                    <asp:HiddenField ID="hfMaKhuVuc" runat="server" Value='<%# Eval("MaKhuVuc") %>' />
                                </div>

                                <!-- DANH SÁCH BÀN CỦA KHU VỰC -->
                                <div class="p-3">
                                    <div class="row row-cols-2 row-cols-sm-3 row-cols-md-4 row-cols-xl-5 g-2">
                                        <asp:Repeater ID="rptBanAn" runat="server">
                                            <ItemTemplate>
                                                <div class="col">
                                                    <div class='table-tile-pro <%# Eval("TrangThai").ToString() == "Trong" ? "state-free" : (Eval("TrangThai").ToString() == "DangPhucVu" ? "state-busy" : "state-reserved") %>'
                                                         onclick="selectTableCard(this)"
                                                         data-id='<%# Eval("MaBan") %>'
                                                         data-name='<%#: Eval("TenBan") %>'
                                                         data-seats='<%# Eval("SoGhe") %>'
                                                         data-status='<%# Eval("TrangThai") %>'
                                                         data-status-label='<%# LayTenTrangThai(Eval("TrangThai").ToString()) %>'
                                                         data-order='<%# Eval("MaDonHang") %>'
                                                         data-total='<%# Eval("TienTamTinh", "{0:N0}") %>'
                                                         data-time='<%# Eval("ThoiGianTao") != DBNull.Value ? string.Format("{0:HH:mm} ({1} phút)", Eval("ThoiGianTao"), Eval("SoPhutNgoi")) : "" %>'
                                                         data-guest='<%#: Eval("TenKhachHang") %>'
                                                         data-phone='<%# Eval("SoDienThoai") %>'>
                                                        <div class="table-tile-pro-top">
                                                            <div class="d-flex align-items-center justify-content-center gap-1 fw-bold small">
                                                                <i class="bi bi-display"></i>
                                                                <span><%#: Eval("TenBan") %></span>
                                                            </div>
                                                            <div class="text-muted" style="font-size:0.72rem;"><%# Eval("SoGhe") %> chỗ</div>
                                                        </div>
                                                        <div class="table-tile-pro-bar">
                                                            <%# LayTenTrangThai(Eval("TrangThai").ToString()) %>
                                                        </div>
                                                    </div>
                                                    <!-- Action links ẩn để kích hoạt postback từ panel chi tiết -->
                                                    <div class="d-none">
                                                        <asp:LinkButton ID="lnkOpen" runat="server" CommandArgument='<%# Eval("MaBan") %>' OnClick="OpenTable" Visible='<%# Eval("TrangThai").ToString() != "DaDat" %>'>Open</asp:LinkButton>
                                                        <asp:LinkButton ID="lnkReceive" runat="server" CommandArgument='<%# Eval("MaDatBan") %>' OnClick="btnNhanBan_Click" Visible='<%# Eval("TrangThai").ToString() == "DaDat" %>'>Receive</asp:LinkButton>
                                                        <asp:LinkButton ID="lnkEdit" runat="server" CommandArgument='<%# Eval("MaBan") %>' OnClick="EditTable" Visible='<%# CanEditTables %>'>Edit</asp:LinkButton>
                                                        <asp:LinkButton ID="lnkDelete" runat="server" CommandArgument='<%# Eval("MaBan") %>' OnClick="btnXoaBan_Click" Visible='<%# CanEditTables && Eval("TrangThai").ToString() == "Trong" %>'>Delete</asp:LinkButton>
                                                    </div>
                                                </div>
                                            </ItemTemplate>
                                        </asp:Repeater>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                </div>

                <!-- CỘT PHẢI: CHI TIẾT BÀN ĐANG CHỌN (MOCKUP 3) -->
                <div class="col-xl-4">
                    <div class="moc-card p-3 sticky-top" style="top: 76px;" id="tableDetailPanel">
                        <div class="d-flex align-items-center justify-content-between mb-2 pb-2 border-bottom">
                            <div class="d-flex align-items-center gap-2">
                                <span class="p-2 rounded-3" style="background:#e9f6ed;color:#2d6a4f;"><i class="bi bi-display"></i></span>
                                <h5 class="fw-bold mb-0" id="dtTableName">Chọn bàn trên sơ đồ</h5>
                            </div>
                            <span class="status-pill status-muted" id="dtTableStatusBadge">Chưa chọn</span>
                        </div>
                        <div class="d-flex flex-wrap gap-2 mb-3 small">
                            <span class="status-pill status-muted"><i class="bi bi-people me-1"></i><span id="dtTableSeats">- chỗ</span></span>
                            <span class="status-pill status-muted"><i class="bi bi-hash me-1"></i>Mã bàn: <span id="dtTableId">-</span></span>
                        </div>

                        <div class="row g-2 mb-3">
                            <div class="col-6">
                                <div class="p-2 rounded-3 bg-light border">
                                    <div class="text-muted" style="font-size:0.72rem;">Khách hàng / Đơn</div>
                                    <div class="fw-bold small text-dark text-truncate" id="dtGuestInfo">-</div>
                                </div>
                            </div>
                            <div class="col-6">
                                <div class="p-2 rounded-3 bg-light border">
                                    <div class="text-muted" style="font-size:0.72rem;">Thời gian sử dụng</div>
                                    <div class="fw-bold small text-dark text-truncate" id="dtTimeInfo">-</div>
                                </div>
                            </div>
                        </div>

                        <div class="rounded-3 px-3 py-2 mb-3 d-flex justify-content-between align-items-center" style="background:#dff0e6;">
                            <span class="fw-bold small text-dark">Tổng cộng tạm tính</span>
                            <strong class="fs-5 text-primary" id="dtTotalAmount">0 đ</strong>
                        </div>

                        <div class="row g-2">
                            <div class="col-6">
                                <button type="button" class="btn btn-sm w-100 py-2 fw-semibold" style="background:#e6f0fc;color:#1d4ed8;" data-bs-toggle="modal" data-bs-target="#modalChuyenBan">
                                    <i class="bi bi-arrow-left-right me-1"></i>Chuyển bàn
                                </button>
                            </div>
                            <div class="col-6">
                                <button type="button" class="btn btn-sm w-100 py-2 fw-semibold" style="background:#efecfa;color:#56429c;" onclick="triggerSelectedAction('edit')">
                                    <i class="bi bi-pencil me-1"></i>Sửa bàn
                                </button>
                            </div>
                            <div class="col-6">
                                <button type="button" class="btn btn-primary btn-sm w-100 py-2 fw-bold" id="dtPrimaryActionBtn" onclick="triggerSelectedAction('primary')">
                                    <i class="bi bi-plus-circle me-1"></i>Mở bàn / Tạo đơn
                                </button>
                            </div>
                            <div class="col-6">
                                <button type="button" class="btn btn-sm w-100 py-2 fw-semibold" style="background:#e9f6ed;color:#1e6b43;" id="dtDeleteBtn" onclick="if(confirm('Xóa bàn trống này khỏi hệ thống?')) triggerSelectedAction('delete')">
                                    <i class="bi bi-trash me-1"></i>Xóa bàn
                                </button>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <script>
            var selectedTableWrap = null;
            function selectTableCard(el) {
                document.querySelectorAll('.table-tile-pro.is-active').forEach(x => x.classList.remove('is-active'));
                el.classList.add('is-active');
                selectedTableWrap = el.parentElement;
                var status = el.dataset.status;
                document.getElementById('dtTableName').textContent = el.dataset.name;
                document.getElementById('dtTableSeats').textContent = el.dataset.seats + ' chỗ';
                document.getElementById('dtTableId').textContent = 'B' + el.dataset.id;
                var badge = document.getElementById('dtTableStatusBadge');
                badge.textContent = el.dataset.statusLabel;
                badge.className = 'status-pill ' + (status === 'Trong' ? 'status-success' : (status === 'DangPhucVu' ? 'status-info' : 'status-danger'));

                if (status === 'DangPhucVu') {
                    document.getElementById('dtGuestInfo').textContent = 'Đơn #' + (el.dataset.order || 'Đang mở');
                    document.getElementById('dtTimeInfo').textContent = el.dataset.time || 'Đang phục vụ';
                    document.getElementById('dtTotalAmount').textContent = (el.dataset.total || '0') + ' đ';
                    document.getElementById('dtPrimaryActionBtn').innerHTML = '<i class="bi bi-receipt-cutoff me-1"></i>Thu tiền / Thêm món';
                } else if (status === 'DaDat') {
                    document.getElementById('dtGuestInfo').textContent = el.dataset.guest || 'Khách đặt trước';
                    document.getElementById('dtTimeInfo').textContent = el.dataset.phone || '-';
                    document.getElementById('dtTotalAmount').textContent = '0 đ';
                    document.getElementById('dtPrimaryActionBtn').innerHTML = '<i class="bi bi-box-arrow-in-right me-1"></i>Nhận bàn';
                } else {
                    document.getElementById('dtGuestInfo').textContent = 'Sẵn sàng đón khách';
                    document.getElementById('dtTimeInfo').textContent = 'Chưa sử dụng';
                    document.getElementById('dtTotalAmount').textContent = '0 đ';
                    document.getElementById('dtPrimaryActionBtn').innerHTML = '<i class="bi bi-plus-circle me-1"></i>Tạo đơn / Mở bàn';
                }
                document.getElementById('dtDeleteBtn').disabled = (status !== 'Trong');
            }
            function triggerSelectedAction(kind) {
                if (!selectedTableWrap) { alert('Vui lòng chọn một bàn trên sơ đồ.'); return; }
                var links = selectedTableWrap.querySelectorAll('.d-none a');
                var target = null;
                if (kind === 'primary') target = Array.from(links).find(a => a.textContent === 'Open' || a.textContent === 'Receive');
                else if (kind === 'edit') target = Array.from(links).find(a => a.textContent === 'Edit');
                else if (kind === 'delete') target = Array.from(links).find(a => a.textContent === 'Delete');
                if (target) target.click();
            }
            document.addEventListener('DOMContentLoaded', function () {
                var first = document.querySelector('.table-tile-pro');
                if (first) selectTableCard(first);
            });
        </script>

        <!-- TAB 2: LỊCH HẸN ĐẶT BÀN (MOCKUP 4) -->
        <div class="tab-pane fade <%= isDatBanTab ? "show active" : "" %>" id="tabLichDatBan" role="tabpanel">
            <div class="row g-3 mb-3">
                <!-- CỘT TRÁI: TẠO ĐẶT BÀN NHANH -->
                <div class="col-lg-4">
                    <div class="moc-card p-3 h-100 d-flex flex-column justify-content-between">
                        <div>
                            <div class="d-flex align-items-center gap-2 mb-2 pb-2 border-bottom">
                                <span class="p-2 rounded-3" style="background:#e9f6ed;color:#2d6a4f;"><i class="bi bi-calendar-plus"></i></span>
                                <div>
                                    <h6 class="fw-bold mb-0">Tạo đặt bàn mới</h6>
                                    <small class="text-muted">Tiếp nhận lịch đặt bàn trước cho khách</small>
                                </div>
                            </div>
                            <div class="p-3 rounded-3 mb-3" style="background:#f6f9f7;border:1px dashed #b7d7c4;">
                                <div class="small text-muted mb-2"><i class="bi bi-info-circle me-1 text-primary"></i>Quy trình tiếp nhận đặt bàn:</div>
                                <ul class="small text-muted ps-3 mb-0">
                                    <li>Nhập tên, SĐT khách và thời gian dự kiến.</li>
                                    <li>Chọn bàn trống phù hợp theo số lượng khách.</li>
                                    <li>Xác nhận &amp; Nhận bàn khi khách đến quán.</li>
                                </ul>
                            </div>
                        </div>
                        <asp:LinkButton runat="server" CssClass="btn btn-primary w-100 py-2 fw-bold" OnClick="NewReservation">
                            <i class="bi bi-calendar-plus me-1"></i>Tạo phiếu đặt bàn mới
                        </asp:LinkButton>
                    </div>
                </div>

                <!-- CỘT PHẢI: TIMELINE LỊCH ĐẶT BÀN -->
                <div class="col-lg-8">
                    <div class="moc-card p-3 h-100">
                        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                            <div class="d-flex align-items-center gap-2">
                                <i class="bi bi-calendar2-week text-primary fs-5"></i>
                                <h6 class="fw-bold mb-0">Lịch đặt bàn theo khung giờ</h6>
                            </div>
                            <div class="d-flex flex-wrap gap-3 small">
                                <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#40916c;"></span>Đã xác nhận</span>
                                <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#3b82f6;"></span>Chờ xác nhận</span>
                                <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#ec4899;"></span>Đã đến</span>
                                <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#94a3b8;"></span>Đã hủy</span>
                            </div>
                        </div>
                        <%
                            var _tlRows = N9_QLCAFE.CafeData.Query(@"SELECT b.TenBan, k.TenKhuVuc, d.NgayGioDenDuKien, d.SoLuongKhach, d.TrangThaiDat, kh.TenKhachHang
                                FROM datban d
                                JOIN banan b ON b.MaBan = d.MaBan
                                JOIN khuvuc k ON k.MaKhuVuc = b.MaKhuVuc
                                JOIN khachhang kh ON kh.MaKhachHang = d.MaKhachHang
                                WHERE CONVERT(date, d.NgayGioDenDuKien) = @ngay
                                ORDER BY k.MaKhuVuc, b.TenBan, d.NgayGioDenDuKien",
                                new System.Data.SqlClient.SqlParameter("@ngay", string.IsNullOrEmpty(txtNgayXemLich.Text) ? DateTime.Today.ToString("yyyy-MM-dd") : txtNgayXemLich.Text));
                        %>
                        <div class="table-responsive">
                            <table class="timeline-table">
                                <thead>
                                    <tr>
                                        <th class="text-start">Bàn / Khu vực</th>
                                        <th>Sáng (08–12h)</th>
                                        <th>Trưa (12–15h)</th>
                                        <th>Chiều (15–18h)</th>
                                        <th>Tối (18–22h)</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <% if (_tlRows.Rows.Count == 0) { %>
                                        <tr><td colspan="5" class="text-center text-muted py-4">Chưa có lịch đặt bàn trong ngày đang chọn.</td></tr>
                                    <% } %>
                                    <% foreach (System.Data.DataRow r in _tlRows.Rows) {
                                        DateTime dt = (DateTime)r["NgayGioDenDuKien"];
                                        int h = dt.Hour;
                                        string st = Convert.ToString(r["TrangThaiDat"]);
                                        string slotCls = st == "DaXacNhan" ? "slot-confirmed" : (st == "ChoNhanBan" ? "slot-pending" : (st == "DaNhanBan" ? "slot-arrived" : "slot-cancelled"));
                                        string pill = string.Format("<span class='timeline-slot-pill {0}'>{1:HH:mm} · {2} khách</span>", slotCls, dt, r["SoLuongKhach"]);
                                    %>
                                    <tr>
                                        <td class="fw-semibold text-dark">
                                            <div><%: r["TenBan"] %></div>
                                            <div class="text-muted" style="font-size:0.68rem;"><%: r["TenKhuVuc"] %></div>
                                        </td>
                                        <td class="text-center"><%= h < 12 ? pill : "" %></td>
                                        <td class="text-center"><%= h >= 12 && h < 15 ? pill : "" %></td>
                                        <td class="text-center"><%= h >= 15 && h < 18 ? pill : "" %></td>
                                        <td class="text-center"><%= h >= 18 ? pill : "" %></td>
                                    </tr>
                                    <% } %>
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>

            <div class="zone-wrapper">
                <div class="zone-header-pro d-flex flex-wrap justify-content-between align-items-center gap-2">
                    <div>
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-calendar2-range me-2 text-primary"></i>Danh sách đặt bàn</h6>
                        <small class="text-muted">Tra cứu, xác nhận và cập nhật trạng thái đặt bàn</small>
                    </div>
                    <div class="d-flex flex-wrap align-items-center gap-2">
                        <asp:TextBox ID="txtSearchDatBan" runat="server" CssClass="form-control form-control-sm" placeholder="Mã phiếu, tên hoặc SĐT" style="width:190px;"></asp:TextBox>
                        <asp:Button runat="server" CssClass="btn btn-sm btn-outline-primary" Text="Tra cứu" OnClick="txtNgayXemLich_TextChanged" />
                        <asp:TextBox ID="txtNgayXemLich" runat="server" TextMode="Date" CssClass="form-control form-control-sm" AutoPostBack="true" OnTextChanged="txtNgayXemLich_TextChanged" style="width: 150px;"></asp:TextBox>
                        <asp:LinkButton runat="server" CssClass="btn btn-sm btn-primary rounded-3" OnClick="NewReservation">
                            <i class="bi bi-plus-lg me-1"></i>Tạo đặt bàn mới
                        </asp:LinkButton>
                    </div>
                </div>

                <div class="table-responsive">
                    <asp:GridView ID="gvLichDatBan" runat="server" AutoGenerateColumns="false" CssClass="table table-hover align-middle mb-0" GridLines="None" EmptyDataText="Không có lịch đặt bàn nào.">
                        <HeaderStyle CssClass="table-light text-secondary small text-uppercase" />
                        <Columns>
                            <asp:BoundField DataField="MaDatBan" HeaderText="Mã Đặt" ItemStyle-CssClass="ps-4 fw-bold text-primary font-monospace" />
                            <asp:BoundField DataField="TenKhachHang" HeaderText="Khách Hàng" ItemStyle-CssClass="fw-semibold" />
                            <asp:BoundField DataField="SoDienThoai" HeaderText="Số Điện Thoại" ItemStyle-CssClass="font-monospace text-secondary" />
                            <asp:BoundField DataField="NgayGioDenDuKien" HeaderText="Thời Gian Hẹn" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                            <asp:BoundField DataField="SoLuongKhach" HeaderText="Số Khách" ItemStyle-CssClass="text-center" />
                            <asp:BoundField DataField="TenBan" HeaderText="Bàn Chỉ Định" ItemStyle-CssClass="fw-bold text-dark" />
                            <asp:BoundField DataField="GhiChu" HeaderText="Ghi Chú" ItemStyle-CssClass="text-muted small" />
                            <asp:TemplateField HeaderText="Trạng Thái">
                                <ItemTemplate>
                                    <span class='badge <%# Eval("TrangThaiDat").ToString() == "DaNhanBan" ? "bg-success" : (Eval("TrangThaiDat").ToString() == "DaHuy" ? "bg-danger" : "badge-soft-reserved") %> rounded-pill'>
                                        <%#: ReservationStatus(Eval("TrangThaiDat")) %>
                                    </span>
                                </ItemTemplate>
                            </asp:TemplateField>
                            <asp:TemplateField HeaderText="Thao Tác" ItemStyle-CssClass="text-end pe-4">
                                <ItemTemplate>
                                    <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-primary" CommandArgument='<%# Eval("MaDatBan") %>'
                                        OnClick="ConfirmReservation" Visible='<%# Eval("TrangThaiDat").ToString() == "ChoNhanBan" %>'>Xác nhận</asp:LinkButton>
                                    <asp:LinkButton runat="server" CssClass="btn btn-sm btn-outline-primary" CommandArgument='<%# Eval("MaDatBan") %>'
                                        OnClick="EditReservation" Visible='<%# Eval("TrangThaiDat").ToString() == "DaXacNhan" || Eval("TrangThaiDat").ToString() == "ChoNhanBan" %>'>Sửa</asp:LinkButton>
                                    <asp:LinkButton ID="btnNhanBan" runat="server" CssClass="btn btn-sm btn-outline-success py-1 px-2 me-1" CommandArgument='<%# Eval("MaDatBan") %>' OnClick="btnNhanBan_Click" Visible='<%# Eval("TrangThaiDat").ToString() == "DaXacNhan" %>'>
                                        <i class="bi bi-box-arrow-in-right me-1"></i>Nhận bàn
                                    </asp:LinkButton>
                                    <asp:LinkButton ID="btnHuyDatBan" runat="server" CssClass="btn btn-sm btn-outline-danger py-1 px-2" CommandArgument='<%# Eval("MaDatBan") %>' OnClick="btnHuyDatBan_Click" OnClientClick="return confirm('Bạn có muốn hủy lịch đặt bàn này?');" Visible='<%# Eval("TrangThaiDat").ToString() == "DaXacNhan" || Eval("TrangThaiDat").ToString() == "ChoNhanBan" %>'>
                                        <i class="bi bi-x-circle"></i>
                                    </asp:LinkButton>
                                </ItemTemplate>
                            </asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL THÊM / SỬA BÀN -->
    <div class="modal fade" id="modalThemBan" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                <div class="modal-header bg-primary text-white py-3">
                    <h6 class="modal-title fw-bold"><i class="bi bi-grid-3x3-gap me-2"></i>Thiết Lập Thông Tin Bàn Ăn</h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="row g-3">
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Tên Hiển Thị Bàn <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtTenBanMoi" runat="server" CssClass="form-control" placeholder="VD: Bàn 07"></asp:TextBox>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Khu Vực Phục Vụ <span class="text-danger">*</span></label>
                            <asp:DropDownList ID="ddlKhuVucThemBan" runat="server" CssClass="form-select"></asp:DropDownList>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Sức Chứa (Số Ghế)</label>
                            <asp:TextBox ID="txtSoGheMoi" runat="server" TextMode="Number" CssClass="form-control" Text="4"></asp:TextBox>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light py-2 px-4">
                    <button type="button" class="btn btn-sm btn-secondary rounded-3" data-bs-dismiss="modal">Đóng</button>
                    <asp:Button ID="btnLuuBanMoi" runat="server" Text="Lưu Dữ Liệu Bàn" CssClass="btn btn-sm btn-primary rounded-3 px-3" OnClick="btnLuuBanMoi_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL CHUYỂN BÀN -->
    <div class="modal fade" id="modalChuyenBan" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                <div class="modal-header bg-warning text-dark py-3">
                    <h6 class="modal-title fw-bold"><i class="bi bi-arrow-left-right me-2"></i>Điều Phối & Chuyển Khách Sang Bàn Khác</h6>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Bàn Hiện Tại (Đang có khách) <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlBanChuyenDi" runat="server" CssClass="form-select"></asp:DropDownList>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Chuyển Sang Bàn Trống <span class="text-danger">*</span></label>
                        <asp:DropDownList ID="ddlBanChuyenDen" runat="server" CssClass="form-select border-primary"></asp:DropDownList>
                    </div>
                </div>
                <div class="modal-footer bg-light py-2 px-4">
                    <button type="button" class="btn btn-sm btn-secondary rounded-3" data-bs-dismiss="modal">Hủy</button>
                    <asp:Button ID="btnXacNhanChuyenBan" runat="server" Text="Xác Nhận Chuyển Bàn" CssClass="btn btn-sm btn-warning rounded-3 fw-semibold text-dark px-3" OnClick="btnXacNhanChuyenBan_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL QUẢN LÝ KHU VỰC -->
    <div class="modal fade" id="modalKhuVuc" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                <div class="modal-header bg-primary text-white py-3">
                    <h6 class="modal-title fw-bold"><i class="bi bi-layers me-2"></i>Thêm Mới Khu Vực Quán</h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Tên Phân Vùng / Khu Vực Mới <span class="text-danger">*</span></label>
                        <asp:TextBox ID="txtTenKhuVucMoi" runat="server" CssClass="form-control" placeholder="VD: Tầng 2"></asp:TextBox>
                    </div>
                    <div class="mb-3">
                        <label class="form-label small fw-semibold">Ghi Chú Mô Tả</label>
                        <asp:TextBox ID="txtGhiChuKhuVuc" runat="server" CssClass="form-control" placeholder="VD: Khu vực phòng lạnh riêng tư..."></asp:TextBox>
                    </div>
                </div>
                <div class="modal-footer bg-light py-2 px-4">
                    <button type="button" class="btn btn-sm btn-secondary rounded-3" data-bs-dismiss="modal">Đóng</button>
                    <asp:Button ID="btnLuuKhuVucMoi" runat="server" Text="Thêm Khu Vực" CssClass="btn btn-sm btn-primary rounded-3 px-3" OnClick="btnLuuKhuVucMoi_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL TẠO / SỬA ĐẶT BÀN -->
    <div class="modal fade" id="modalTaoDatBan" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-lg modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg rounded-4 overflow-hidden">
                <div class="modal-header bg-primary text-white py-3">
                    <h6 class="modal-title fw-bold"><i class="bi bi-calendar-plus me-2"></i>Phiếu Đặt Bàn Trước Cho Khách</h6>
                    <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <div class="row g-3">
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Họ Tên Khách Hàng <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtTenKhachDat" runat="server" CssClass="form-control" placeholder="Nhập tên khách..."></asp:TextBox>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label small fw-semibold">Số Điện Thoại <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtSDTKhachDat" runat="server" CssClass="form-control" placeholder="VD: 0912xxxxxx"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Ngày Đến <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtNgayDenDat" runat="server" TextMode="Date" CssClass="form-control"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Giờ Đến Dự Kiến <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtGioDenDat" runat="server" TextMode="Time" CssClass="form-control"></asp:TextBox>
                        </div>
                        <div class="col-md-4">
                            <label class="form-label small fw-semibold">Số Lượng Khách <span class="text-danger">*</span></label>
                            <asp:TextBox ID="txtSoLuongKhachDat" runat="server" TextMode="Number" CssClass="form-control" Text="4"></asp:TextBox>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Chỉ Định Bàn Trống <span class="text-danger">*</span></label>
                            <asp:DropDownList ID="ddlBanDatTruoc" runat="server" CssClass="form-select"></asp:DropDownList>
                        </div>
                        <div class="col-12">
                            <label class="form-label small fw-semibold">Ghi Chú Yêu Cầu</label>
                            <asp:TextBox ID="txtGhiChuDat" runat="server" TextMode="MultiLine" Rows="2" CssClass="form-control" placeholder="VD: Cần góc yên tĩnh..."></asp:TextBox>
                        </div>
                    </div>
                </div>
                <div class="modal-footer bg-light py-2 px-4">
                    <button type="button" class="btn btn-sm btn-secondary rounded-3" data-bs-dismiss="modal">Đóng</button>
                    <asp:Button ID="btnLuuDatBan" runat="server" Text="Lưu Thông Tin Đặt Bàn" CssClass="btn btn-sm btn-primary rounded-3 px-3" OnClick="btnLuuDatBan_Click" />
                </div>
            </div>
        </div>
    </div>

</asp:Content>
