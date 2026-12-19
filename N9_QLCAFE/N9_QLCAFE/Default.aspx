<%@ Page Title="Tổng quan" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="N9_QLCAFE._Default" %>
<asp:Content runat="server" ContentPlaceHolderID="HeadContent">
    <style>
        @media print { .app-sidebar, .app-topbar, footer, .report-actions, .moc-banner { display: none !important; } .app-main { margin: 0 !important; } }
        .donut-ring {
            width: 124px;
            height: 124px;
            border-radius: 50%;
            display: flex;
            align-items: center;
            justify-content: center;
            flex-shrink: 0;
        }
        .donut-hole {
            width: 82px;
            height: 82px;
            border-radius: 50%;
            background: #ffffff;
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            line-height: 1.1;
        }
    </style>
</asp:Content>
<asp:Content runat="server" ContentPlaceHolderID="MainContent">

<% if (!IsReportView) { %>
    <!-- HERO BANNER (MOCKUP 1) -->
    <section class="moc-banner">
        <div class="moc-banner-text">
            <div class="moc-banner-kicker">Chào mừng trở lại,</div>
            <div class="moc-banner-title">Mộc Café 🌿</div>
            <p class="moc-banner-sub">Hệ thống quản lý quán cà phê đơn giản và hiệu quả</p>
        </div>
        <div class="moc-banner-art">
            <img src="Content/moc-banner-art.png" alt="" />
        </div>
    </section>

    <!-- 4 PASTEL KPI CARDS -->
    <div class="row g-3 mb-3">
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-mint">
                <div class="kpi-icon-box"><i class="bi bi-cash-coin"></i></div>
                <div>
                    <div class="kpi-label">Doanh thu trước hoàn hôm nay</div>
                    <div class="kpi-value"><%: TodayRevenue.ToString("N0") %> đ</div>
                    <div class="kpi-sub">↑ Cập nhật theo hóa đơn</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M18 22h28l-3 30a4 4 0 0 1-4 4H25a4 4 0 0 1-4-4l-3-30z" fill="#74c69d"/><path d="M15 22h34v-4a3 3 0 0 0-3-3H18a3 3 0 0 0-3 3v4z" fill="#52b788"/><path d="M32 8l6 7" stroke="#2d6a4f" stroke-width="3" stroke-linecap="round"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-blue">
                <div class="kpi-icon-box"><i class="bi bi-cart3"></i></div>
                <div>
                    <div class="kpi-label">Đơn hàng hôm nay</div>
                    <div class="kpi-value"><%: TodayOrders %></div>
                    <div class="kpi-sub">Đang phục vụ: <%: ServingOrders %> đơn</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M20 20h24l-2.5 34h-19L20 20z" fill="#60a5fa"/><rect x="17" y="14" width="30" height="6" rx="2" fill="#3b82f6"/><path d="M26 20l1 34M38 20l-1 34" stroke="#eff6ff" stroke-width="2" opacity="0.5"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-peach">
                <div class="kpi-icon-box"><i class="bi bi-bar-chart-fill"></i></div>
                <div>
                    <div class="kpi-label">Giá trị đơn trung bình</div>
                    <div class="kpi-value"><%: AvgOrderValue.ToString("N0") %> đ</div>
                    <div class="kpi-sub">Trên mỗi hóa đơn</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><path d="M14 26h30v12a14 14 0 0 1-14 14h-2a14 14 0 0 1-14-14V26z" fill="#f87171"/><path d="M44 30h4a5 5 0 0 1 0 10h-4" stroke="#ef4444" stroke-width="3.5"/><ellipse cx="29" cy="26" rx="15" ry="4" fill="#fca5a5"/><ellipse cx="29" cy="54" rx="18" ry="3" fill="#fca5a5"/></svg>
            </div>
        </div>
        <div class="col-6 col-lg-3">
            <div class="kpi-pastel kpi-lavender">
                <div class="kpi-icon-box"><i class="bi bi-people-fill"></i></div>
                <div>
                    <div class="kpi-label">Khách hàng hôm nay</div>
                    <div class="kpi-value"><%: TodayCustomers %></div>
                    <div class="kpi-sub">Lượt khách tại quán</div>
                </div>
                <svg class="kpi-svg-art" viewBox="0 0 64 64" fill="none"><circle cx="26" cy="24" r="8" fill="#8b5cf6"/><path d="M12 48c0-7.7 6.3-14 14-14s14 6.3 14 14v4H12v-4z" fill="#8b5cf6"/><circle cx="44" cy="27" r="6" fill="#a78bfa"/><path d="M36 48c0-5.5 4-10 9-10s9 4.5 9 10v4H36v-4z" fill="#a78bfa"/></svg>
            </div>
        </div>
    </div>

    <!-- MIDDLE ROW: 7-DAY REVENUE + ORDER STATS + QUICK ACTIONS -->
    <div class="row g-3 mb-3">
        <!-- Doanh thu trước hoàn · 7 ngày -->
        <div class="col-lg-5">
            <div class="moc-card p-3 h-100">
                <div class="moc-card-header">
                    <h2 class="moc-card-title">Doanh thu trước hoàn · 7 ngày</h2>
                    <a href="Default.aspx?view=report" class="small fw-semibold text-primary">Chi tiết →</a>
                </div>
                <% decimal axisMax = Max7Days > 0 ? Max7Days : 10000000m; %>
                <div class="bar-chart-with-axis">
                    <div class="bar-y-axis">
                        <span><%: (axisMax).ToString("N0") %></span>
                        <span><%: (axisMax * 0.75m).ToString("N0") %></span>
                        <span><%: (axisMax * 0.50m).ToString("N0") %></span>
                        <span><%: (axisMax * 0.25m).ToString("N0") %></span>
                        <span>0</span>
                    </div>
                    <div class="bar-plot-area">
                        <% foreach (System.Data.DataRow row in Last7Days.Rows) {
                            decimal val = (decimal)row["DoanhThu"];
                            int pct = Max7Days > 0 ? Math.Max(8, (int)(val * 100m / Max7Days)) : 8;
                            bool isPeak = Max7Days > 0 && val == Max7Days;
                        %>
                            <div class="bar-col <%= isPeak ? "is-peak" : "" %>" title="<%: ((DateTime)row["Ngay"]).ToString("dd/MM") %>: <%: val.ToString("N0") %> đ">
                                <% if (isPeak) { %><span class="bar-peak-pill"><%: val.ToString("N0") %> đ</span><% } %>
                                <div class="bar-fill" style="height: <%: pct %>%;"></div>
                                <span class="bar-label"><%: ((DateTime)row["Ngay"]).ToString("dd/MM") %></span>
                            </div>
                        <% } %>
                    </div>
                </div>
            </div>
        </div>

        <!-- Thống kê đơn hàng -->
        <div class="col-lg-4">
            <div class="moc-card p-3 h-100">
                <div class="moc-card-header">
                    <h2 class="moc-card-title">Thống kê đơn hàng</h2>
                </div>
                <%
                    long tot = TotalOrdersAll > 0 ? TotalOrdersAll : 1;
                    int pDone = (int)Math.Round(CompletedOrders * 100.0 / tot);
                    int pServ = (int)Math.Round(ServingOrders * 100.0 / tot);
                    int pCancel = Math.Max(0, 100 - pDone - pServ);
                    int pDoneEnd = pDone;
                    int pServEnd = Math.Min(100, pDone + pServ);
                %>
                <div class="d-flex align-items-center justify-content-between gap-3 py-2">
                    <div class="donut-ring" style="background: conic-gradient(#74c69d 0% <%: pDoneEnd %>%, #93c5fd <%: pDoneEnd %>% <%: pServEnd %>%, #fca5a5 <%: pServEnd %>% 100%);">
                        <div class="donut-hole">
                            <span class="fw-bold fs-4 text-dark"><%: TotalOrdersAll %></span>
                            <span class="small text-muted">đơn</span>
                        </div>
                    </div>
                    <div class="flex-grow-1 small">
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span><span class="d-inline-block rounded-circle me-2" style="width:9px;height:9px;background:#74c69d;"></span>Hoàn thành</span>
                            <strong><%: CompletedOrders %> (<%: pDone %>%)</strong>
                        </div>
                        <div class="d-flex justify-content-between align-items-center mb-2">
                            <span><span class="d-inline-block rounded-circle me-2" style="width:9px;height:9px;background:#93c5fd;"></span>Đang phục vụ</span>
                            <strong><%: ServingOrders %> (<%: pServ %>%)</strong>
                        </div>
                        <div class="d-flex justify-content-between align-items-center">
                            <span><span class="d-inline-block rounded-circle me-2" style="width:9px;height:9px;background:#fca5a5;"></span>Hủy</span>
                            <strong><%: CancelledOrders %> (<%: pCancel %>%)</strong>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Thao tác nhanh -->
        <div class="col-lg-3">
            <div class="moc-card p-3 h-100">
                <div class="moc-card-header">
                    <h2 class="moc-card-title">Thao tác nhanh</h2>
                </div>
                <div class="row g-2">
                    <div class="col-6">
                        <a href="GoiMonThanhToan.aspx" class="quick-tile tile-mint">
                            <i class="bi bi-cup-hot"></i>
                            <span>Gọi món</span>
                        </a>
                    </div>
                    <div class="col-6">
                        <a href="BanVaDatBan.aspx?tab=datban" class="quick-tile tile-blue">
                            <i class="bi bi-calendar-plus"></i>
                            <span>Đặt bàn</span>
                        </a>
                    </div>
                    <div class="col-6">
                        <a href="DoUong.aspx" class="quick-tile tile-amber">
                            <i class="bi bi-cup-straw"></i>
                            <span>Thêm đồ uống</span>
                        </a>
                    </div>
                    <div class="col-6">
                        <a href="Default.aspx?view=report" class="quick-tile tile-lavender">
                            <i class="bi bi-bar-chart-line"></i>
                            <span>Xem báo cáo</span>
                        </a>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- BOTTOM ROW: TABLE STATUS + RECENT ORDERS -->
    <div class="row g-3">
        <!-- Tình trạng bàn -->
        <div class="col-lg-6">
            <div class="moc-card p-3 h-100">
                <div class="moc-card-header flex-wrap">
                    <h2 class="moc-card-title">Tình trạng bàn</h2>
                    <div class="d-flex flex-wrap gap-3 small">
                        <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#40916c;"></span>Trống (<%: FreeTableCount %>)</span>
                        <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#3b82f6;"></span>Đang sử dụng (<%: BusyTableCount %>)</span>
                        <span><span class="d-inline-block rounded-circle me-1" style="width:8px;height:8px;background:#ef4444;"></span>Đã đặt trước (<%: ReservedTableCount %>)</span>
                    </div>
                </div>
                <div class="filter-pills mb-3">
                    <button type="button" class="filter-pill active" onclick="filterDashTables('all', this)">Tất cả (<%: Tables.Rows.Count %> bàn)</button>
                    <% foreach (System.Data.DataRow area in Areas.Rows) { %>
                        <button type="button" class="filter-pill" onclick="filterDashTables('<%: area["MaKhuVuc"] %>', this)"><%: area["TenKhuVuc"] %> (<%: area["SoBan"] %>)</button>
                    <% } %>
                </div>
                <div class="row row-cols-2 row-cols-sm-3 row-cols-md-5 g-2">
                    <% foreach (System.Data.DataRow tb in Tables.Rows) {
                        string st = Convert.ToString(tb["TrangThai"]);
                        string cls = st == "Trong" ? "state-free" : (st == "DangPhucVu" ? "state-busy" : "state-reserved");
                        string stText = st == "Trong" ? "Trống" : (st == "DangPhucVu" ? "Đang sử dụng" : "Đã đặt trước");
                    %>
                    <div class="col dash-table-item" data-area="<%: tb["MaKhuVuc"] %>">
                        <a href="BanVaDatBan.aspx" class="table-tile <%: cls %>">
                            <i class="bi bi-display" style="font-size:1rem;"></i>
                            <strong class="small"><%: tb["TenBan"] %></strong>
                            <span style="font-size:0.72rem;"><%: stText %></span>
                        </a>
                    </div>
                    <% } %>
                </div>
            </div>
        </div>

        <!-- Đơn hàng gần nhất -->
        <div class="col-lg-6">
            <div class="moc-card p-3 h-100">
                <div class="moc-card-header">
                    <h2 class="moc-card-title">Đơn hàng gần nhất</h2>
                    <a href="GoiMonThanhToan.aspx#invoiceHistory" class="small fw-semibold text-primary">Xem tất cả →</a>
                </div>
                <div class="table-responsive">
                    <table class="table mb-0">
                        <thead>
                            <tr>
                                <th>Mã đơn</th>
                                <th>Bàn</th>
                                <th>Thời gian</th>
                                <th>Tổng tiền</th>
                                <th>Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% if (RecentOrders.Rows.Count == 0) { %>
                                <tr><td colspan="5" class="text-center text-muted py-4">Chưa có đơn hàng nào.</td></tr>
                            <% } %>
                            <% foreach (System.Data.DataRow ord in RecentOrders.Rows) {
                                string st = Convert.ToString(ord["TrangThaiDon"]);
                                string pillCls = st == "DaThanhToan" ? "status-success" : (st == "DangPhucVu" || st == "DaGop" ? "status-info" : "status-danger");
                                string pillTxt = st == "DaThanhToan" ? "Hoàn thành" : (st == "DangPhucVu" ? "Đang phục vụ" : st == "DaGop" ? "Đã gộp" : "Hủy");
                            %>
                            <tr>
                                <td class="fw-semibold"><%: ord["MaDonHang"] %></td>
                                <td><%: ord["TenBan"] %></td>
                                <td><%: ((DateTime)ord["ThoiGianTao"]).ToString("HH:mm") %></td>
                                <td class="fw-semibold"><%: Convert.ToDecimal(ord["TongTien"]).ToString("N0") %> đ</td>
                                <td><span class="status-pill <%: pillCls %>"><%: pillTxt %></span></td>
                            </tr>
                            <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <script>
        function filterDashTables(areaId, btn) {
            document.querySelectorAll('.filter-pills .filter-pill').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            document.querySelectorAll('.dash-table-item').forEach(el => {
                el.hidden = (areaId !== 'all' && el.dataset.area !== areaId);
            });
        }
    </script>

<% } else { %>
    <!-- REPORT VIEW (?view=report) -->
    <section class="moc-banner">
        <div class="moc-banner-text">
            <div class="moc-banner-title">Thống kê &amp; Báo cáo <span style="color:#2d6a4f;">Mộc Café</span> 🌿</div>
            <p class="moc-banner-sub">Phân tích doanh thu theo kỳ, top món bán chạy và xuất báo cáo Excel / PDF</p>
        </div>
        <div class="moc-banner-art">
            <img src="Content/moc-banner-art.png" alt="" />
        </div>
    </section>

    <div class="moc-card p-3 mb-3 report-actions">
        <div class="row g-2 align-items-end">
            <div class="col-md-2">
                <label class="form-label small fw-semibold" for="period">Kỳ báo cáo</label>
                <select class="form-select" id="period" name="period">
                    <option value="day" <%: Period == "day" ? "selected" : "" %>>Ngày</option>
                    <option value="month" <%: Period == "month" ? "selected" : "" %>>Tháng</option>
                    <option value="year" <%: Period == "year" ? "selected" : "" %>>Năm</option>
                    <option value="range" <%: Period == "range" ? "selected" : "" %>>Khoảng ngày</option>
                </select>
            </div>
            <div class="col-md-3">
                <label class="form-label small fw-semibold" for="fromDate">Ngày tham chiếu / Từ ngày</label>
                <input type="date" class="form-control" id="fromDate" name="fromDate" value="<%: FromDate %>" />
            </div>
            <div class="col-md-2">
                <label class="form-label small fw-semibold" for="toDate">Đến ngày</label>
                <input type="date" class="form-control" id="toDate" name="toDate" value="<%: ToDate %>" />
            </div>
            <div class="col-md-5 d-flex flex-wrap gap-2">
                <asp:Button runat="server" Text="Xem báo cáo" CssClass="btn btn-primary" />
                <asp:Button runat="server" Text="Tải Excel" CssClass="btn btn-outline-primary" OnClick="ExportExcel" />
                <button type="button" class="btn btn-outline-primary" onclick="window.print()">In / Lưu PDF</button>
            </div>
        </div>
    </div>

    <% if (ErrorMessage != null) { %><p class="alert alert-danger"><%: ErrorMessage %></p><% } %>
    <% if (Report != null) { %>
        <p class="small text-muted fw-semibold mb-2">Kỳ đang xem: <%: ReportCaption %></p>
        <div class="row g-3 mb-3">
            <div class="col-md-4">
                <div class="kpi-pastel kpi-mint">
                    <div class="kpi-icon-box"><i class="bi bi-cash-stack"></i></div>
                    <div><div class="kpi-label">Doanh thu trước hoàn</div><div class="kpi-value"><%: Revenue.ToString("N0") %> đ</div></div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="kpi-pastel kpi-blue">
                    <div class="kpi-icon-box"><i class="bi bi-receipt"></i></div>
                    <div><div class="kpi-label">Đơn đã thanh toán</div><div class="kpi-value"><%: OrderCount %></div></div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="kpi-pastel kpi-peach">
                    <div class="kpi-icon-box"><i class="bi bi-cup-straw"></i></div>
                    <div><div class="kpi-label">Ly đã bán</div><div class="kpi-value"><%: DrinkCount %></div></div>
                </div>
            </div>
        </div>
        <div class="row g-3">
            <section class="col-lg-7">
                <div class="moc-card p-3 h-100">
                    <h2 class="moc-card-title mb-3">Biểu đồ doanh thu</h2>
                    <% if (Report.Rows.Count == 0) { %><p class="text-muted mb-0">Chưa có hóa đơn trong kỳ.</p><% } %>
                    <% foreach (System.Data.DataRow row in Report.Rows) { %>
                        <div class="mb-2">
                            <div class="d-flex justify-content-between small fw-semibold">
                                <span><%: ((DateTime)row["Ngay"]).ToString(Period == "year" ? "MM/yyyy" : "dd/MM/yyyy") %></span>
                                <span><%: ((decimal)row["DoanhThu"]).ToString("N0") %> đ</span>
                            </div>
                            <div class="progress" style="height:10px; background:#eaf2ec;">
                                <div class="progress-bar bg-primary" style="width:<%: BarWidth((decimal)row["DoanhThu"]) %>%"></div>
                            </div>
                        </div>
                    <% } %>
                </div>
            </section>
            <section class="col-lg-5">
                <div class="moc-card p-3 h-100">
                    <h2 class="moc-card-title mb-3">5 món bán chạy</h2>
                    <% if (TopDrinks.Rows.Count == 0) { %><p class="text-muted mb-0">Chưa có món được bán trong kỳ.</p><% } %>
                    <ol class="list-group list-group-numbered list-group-flush">
                        <% foreach (System.Data.DataRow row in TopDrinks.Rows) { %>
                            <li class="list-group-item px-0"><%: row["TenDoUong"] %><span class="float-end fw-bold text-primary"><%: row["SoLuong"] %> ly</span></li>
                        <% } %>
                    </ol>
                    <hr />
                    <div class="d-flex justify-content-between small mb-1"><span>Tiền mặt</span><strong><%: Cash.ToString("N0") %> đ</strong></div>
                    <div class="d-flex justify-content-between small"><span>Chuyển khoản</span><strong><%: Transfer.ToString("N0") %> đ</strong></div>
                </div>
            </section>
        </div>
    <% } %>
<% } %>
</asp:Content>
