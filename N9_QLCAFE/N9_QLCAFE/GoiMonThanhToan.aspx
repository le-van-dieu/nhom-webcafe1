<%@ Page Title="Gọi món & Đơn hàng" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="GoiMonThanhToan.aspx.cs" Inherits="N9_QLCAFE.GoiMonThanhToan" %>
<asp:Content runat="server" ContentPlaceHolderID="HeadContent">
    <link rel="stylesheet" href="Content/cafe-sales.css?v=1" />
    <style>
        .pos-bill { border-top: 4px solid var(--moc-green); }
        .pos-bill input[type=number] { min-width: 50px; max-width: 62px; padding-left: 0.3rem; padding-right: 0.3rem; }
        .pos-bill #mixedCash, .pos-bill #discount { max-width: 100%; padding-inline: .65rem; }
        .pos-info-pill strong { overflow-wrap: anywhere; }
        .pos-bill table { font-size: .82rem; }
        .pos-bill th, .pos-bill td { vertical-align: middle; padding: 0.48rem 0.38rem !important; }
        .pos-bill td input[type=text] { min-width: 68px; }
        .pos-info-bar {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(210px, 1fr));
            gap: 0.75rem;
            margin-bottom: 1rem;
        }
        .pos-info-pill {
            background: #ffffff;
            border: 1px solid var(--moc-border);
            border-radius: 12px;
            padding: 0.6rem 0.85rem;
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 0.5rem;
        }
        .pay-method-tile {
            border: 1.5px solid var(--moc-border);
            border-radius: 12px;
            padding: 0.65rem;
            text-align: center;
            cursor: pointer;
            font-size: 0.82rem;
            font-weight: 700;
            background: #ffffff;
            transition: all 0.15s ease;
        }
        .pay-method-tile.active {
            border-color: var(--moc-green);
            background: #e9f6ed;
            color: var(--moc-green-dark);
        }
        .qr-payment-box { background: #f4fbf6; border: 1px solid #cde9d5; }
        .qr-payment-image { width: 220px; height: 220px; max-width: 100%; object-fit: contain; background: #fff; border-radius: 10px; padding: 8px; }
        @media print {
            body * { visibility: hidden; }
            #receipt, #receipt * { visibility: visible; }
            #receipt { position: absolute; inset: 0 auto auto 0; width: 100%; }
            #receipt .print-hide { display: none; }
        }
    </style>
</asp:Content>
<asp:Content runat="server" ContentPlaceHolderID="MainContent">
    <asp:Label ID="message" runat="server" CssClass="alert alert-info d-block" Visible="false" role="status" />

    <asp:Panel ID="orderPanel" runat="server">
        <!-- HERO BANNER (MOCKUP 2) -->
        <section class="moc-banner">
            <div class="moc-banner-text">
                <div class="moc-banner-title">Gọi món &amp; Đơn hàng 🌿</div>
                <p class="moc-banner-sub">Tạo đơn nhanh, phục vụ khách hàng thuận tiện</p>
            </div>
            <div class="moc-banner-art">
                <img src="Content/moc-banner-art.png" alt="" />
            </div>
        </section>

        <% if (CanCollect && !ShiftOpen) { %>
        <div class="alert alert-warning d-flex align-items-center justify-content-between gap-2">Bạn cần mở ca trước khi nhận tiền.
            <a class="btn btn-sm btn-primary" href="VanHanh.aspx?tab=shift">Mở ca</a></div>
        <% } %>
        <div id="sales" class="sale-tools" data-order="<%: orders.SelectedValue %>">
            <a href="BanOffline.html" class="btn btn-sm btn-outline-primary">Bán khi mất mạng</a>
            <span id="saleState" role="status"></span><span id="saleActions"></span>
        </div>
        <div id="salePending" class="alert alert-warning py-2 small" hidden></div>
        <dialog id="saleDialog" class="sale-dialog" aria-labelledby="saleTitle"></dialog>
        <script defer src="Scripts/cafe-sales.js?v=1"></script>
        <!-- BAR CHỌN BÀN & THÔNG TIN ĐƠN (MOCKUP 2) -->
        <div class="pos-info-bar">
            <div class="pos-info-pill">
                <div class="rounded-3 d-flex align-items-center justify-content-center flex-shrink-0" style="width:36px;height:36px;background:#e9f6ed;color:#2d6a4f;">
                    <i class="bi bi-display"></i>
                </div>
                <div class="flex-grow-1 min-w-0">
                    <asp:DropDownList ID="tables" runat="server" CssClass="form-select form-select-sm border-0 fw-bold p-0 bg-transparent shadow-none" AutoPostBack="true" OnSelectedIndexChanged="CreateOrder" />
                    <div class="text-muted" style="font-size:0.72rem;">Chọn bàn phục vụ</div>
                </div>
                <asp:Button ID="openSelected" runat="server" CssClass="btn btn-sm btn-primary" Visible="false" Text="Mở bàn" OnClick="CreateOrder" />
            </div>
            <div class="pos-info-pill">
                <i class="bi bi-people text-muted fs-5"></i>
                <span class="small text-muted">Khách:</span>
                <strong class="small text-dark">Tại quán</strong>
                <a href="BanVaDatBan.aspx" class="ms-auto text-muted small" title="Sơ đồ bàn"><i class="bi bi-grid-1x2"></i></a>
            </div>
            <div class="pos-info-pill">
                <i class="bi bi-receipt text-muted fs-5"></i>
                <span class="small text-muted">Đơn hàng:</span>
                <strong class="small text-dark"><%: !string.IsNullOrEmpty(orders.SelectedValue) ? "#" + orders.SelectedValue : "Chưa chọn" %></strong>
                <% if (!string.IsNullOrEmpty(orders.SelectedValue)) { %>
                    <span class="status-pill status-info ms-auto">Đang gọi món</span>
                <% } %>
            </div>
            <div class="pos-info-pill">
                <i class="bi bi-clock text-muted fs-5"></i>
                <span class="small text-dark fw-semibold"><%: !string.IsNullOrEmpty(orderCaption.Text) ? orderCaption.Text : "Chưa mở bàn" %></span>
                <a href="#invoiceHistory" class="ms-auto text-muted small" title="Lịch sử hóa đơn"><i class="bi bi-clock-history"></i></a>
            </div>
            <div style="display:none" aria-hidden="true">
                <asp:DropDownList ID="orders" runat="server" />

            </div>
        </div>

        <asp:Panel ID="emptyOrder" runat="server" CssClass="moc-card p-5 text-center mb-3">
            <div class="mx-auto mb-2 rounded-circle d-flex align-items-center justify-content-center" style="width:56px;height:56px;background:#e9f6ed;color:#2d6a4f;font-size:1.5rem;">
                <i class="bi bi-cup-hot"></i>
            </div>
            <h2 class="h5 fw-bold">Chọn bàn để bắt đầu gọi món</h2>
            <p class="text-muted small mb-0">Chọn bàn trống ở trên để mở đơn mới, hoặc chọn bàn đang phục vụ để gọi thêm món và thanh toán.</p>
        </asp:Panel>

        <asp:Panel ID="servicePanel" runat="server" Visible="false">
            <div class="row g-3">
                <!-- CỘT TRÁI: MENU ĐỒ UỐNG -->
                <section class="col-xl-7 col-lg-7">
                    <div class="moc-card p-3 h-100">
                        <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
                            <h2 class="moc-card-title">Menu đồ uống</h2>
                            <div class="position-relative" style="min-width: 230px; flex-grow:1; max-width:300px;">
                                <i class="bi bi-search position-absolute text-muted" style="left:12px;top:50%;transform:translateY(-50%);font-size:0.85rem;"></i>
                                <input id="menuSearch" type="search" class="form-control form-control-sm rounded-pill ps-4" placeholder="Tìm đồ uống (ví dụ: cà phê, latte...)" oninput="filterMenu(this.value)" />
                            </div>
                        </div>

                        <!-- Category Pills -->
                        <div class="filter-pills mb-3" id="posCatPills">
                            <button type="button" class="filter-pill active" onclick="filterCategory('', this)"><i class="bi bi-cup-hot"></i> Tất cả</button>
                            <button type="button" class="filter-pill" onclick="filterCategory('cà phê', this)"><i class="bi bi-cup"></i> Cà phê</button>
                            <button type="button" class="filter-pill" onclick="filterCategory('trà', this)"><i class="bi bi-leaf"></i> Trà</button>
                            <button type="button" class="filter-pill" onclick="filterCategory('trà sữa', this)"><i class="bi bi-cup-straw"></i> Trà sữa</button>
                            <button type="button" class="filter-pill" onclick="filterCategory('sinh tố', this)"><i class="bi bi-snow"></i> Sinh tố</button>
                            <button type="button" class="filter-pill" onclick="filterCategory('nước ép', this)"><i class="bi bi-droplet"></i> Nước ép</button>
                            <button type="button" class="filter-pill" onclick="filterCategory('bánh', this)"><i class="bi bi-three-dots"></i> Đồ khác</button>
                        </div>

                        <div class="pos-menu">
                            <asp:Repeater ID="menu" runat="server">
                                <ItemTemplate>
                                    <div class="pos-menu-item" data-search='<%#: Eval("TenDoUong") + " " + Eval("TenDanhMuc") %>' data-cat='<%#: Eval("TenDanhMuc") %>'>
                                        <button type="button" class="pos-product-pro w-100 text-decoration-none" data-product='<%#: Eval("MaDoUong") %>' <%# (bool)Eval("ConHang") ? "" : "disabled" %>>
                                            <i class="bi bi-heart pos-fav-icon"></i>
                                            <img src='<%# ProductImage(Eval("HinhAnh")) %>' alt="" loading="lazy" onerror="this.onerror=null;this.src='Content/moc-logo-v2.svg'" />
                                            <strong class="small text-dark text-truncate w-100 mt-1"><%#: Eval("TenDoUong") %></strong>
                                            <span class="text-primary fw-bold small"><%#: string.Format("{0:N0} đ",Eval("GiaBanHienTai")) %></span>
                                            <span class="pos-add-btn w-100"><%# (bool)Eval("ConHang") ? "+ Thêm" : "Hết nguyên liệu" %></span>
                                        </button>
                                    </div>
                                </ItemTemplate>
                            </asp:Repeater>
                        </div>
                        <p id="menuEmpty" class="text-muted small mt-3 mb-0" hidden>Không tìm thấy món phù hợp.</p>
                    </div>
                </section>

                <!-- CỘT PHẢI: ĐƠN HÀNG HIỆN TẠI & THANH TOÁN -->
                <section class="col-xl-5 col-lg-5">
                    <div class="moc-card p-3 pos-bill h-100 d-flex flex-column">
                        <div class="d-flex align-items-center justify-content-between gap-2 mb-2 pb-2 border-bottom">
                            <div class="d-flex align-items-center gap-2">
                                <div class="rounded-3 d-flex align-items-center justify-content-center" style="width:30px;height:30px;background:#e9f6ed;color:#2d6a4f;">
                                    <i class="bi bi-cart3"></i>
                                </div>
                                <div>
                                    <h2 class="moc-card-title mb-0">Đơn hàng hiện tại · <asp:Label ID="tableTitle" runat="server" /></h2>
                                    <asp:Label ID="orderCaption" runat="server" CssClass="small text-muted d-block" style="font-size:0.74rem;" />
                                </div>
                            </div>
                            <asp:Button ID="cancelEmpty" runat="server" CssClass="btn btn-sm btn-outline-danger rounded-3" Text="Xóa đơn" OnClick="CancelEmptyOrder" OnClientClick="return confirm('Đóng đơn chưa có món và trả bàn về trống?')" />
                        </div>

                        <div class="table-responsive flex-grow-1">
                            <asp:GridView ID="lines" runat="server" AutoGenerateColumns="false" DataKeyNames="DongId,SoLuong,GhiChuMon" CssClass="table align-middle mb-2"
                                EmptyDataText="Chạm vào món bên trái để thêm vào đơn." OnRowCommand="ChangeLine">
                                <Columns>
                                    <asp:BoundField DataField="TenDoUong" HeaderText="Món" ItemStyle-CssClass="fw-semibold text-dark" />
                                    <asp:TemplateField HeaderText="SL">
                                        <ItemTemplate><asp:TextBox ID="lineQuantity" runat="server" Text='<%# Bind("SoLuong") %>' CssClass="form-control form-control-sm text-center" TextMode="Number" min="1" max="999" aria-label="Số lượng" style="width:56px;" /></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:TemplateField HeaderText="Ghi chú">
                                        <ItemTemplate><asp:TextBox ID="lineNote" runat="server" Text='<%# Bind("GhiChuMon") %>' CssClass="form-control form-control-sm" MaxLength="255" placeholder="Ít đá, ít đường..." aria-label="Ghi chú món" /></ItemTemplate>
                                    </asp:TemplateField>
                                    <asp:BoundField DataField="ThanhTien" HeaderText="Thành tiền" DataFormatString="{0:N0} đ" ItemStyle-CssClass="fw-bold text-nowrap" />
                                    <asp:TemplateField>
                                        <ItemTemplate>
                                            <div class="d-flex gap-1">
                                                <asp:LinkButton runat="server" CommandName="SaveLine" CssClass="btn btn-sm btn-outline-primary px-2" title="Lưu thay đổi"><i class="bi bi-check2"></i></asp:LinkButton>
                                                <asp:LinkButton runat="server" CommandName="RemoveLine" CssClass="btn btn-sm btn-outline-danger px-2" title="Xóa món" OnClientClick="return confirm('Xóa món này khỏi đơn?')"><i class="bi bi-trash"></i></asp:LinkButton>
                                            </div>
                                        </ItemTemplate>
                                    </asp:TemplateField>
                                </Columns>
                            </asp:GridView>
                        </div>

                        <input class="form-control form-control-sm mt-2" name="removeReason" maxlength="250" placeholder="Lý do khi hủy hoặc giảm món" aria-label="Lý do hủy hoặc giảm món" />
                        <% if (CanCollect) { %>
                        <div class="row g-2 border-top pt-2 mt-1">
                            <div class="col-sm-6">
                                <label for="memberPhone" class="form-label small fw-semibold mb-1">SĐT thành viên (ưu đãi)</label>
                                <input id="memberPhone" name="memberPhone" class="form-control form-control-sm" maxlength="15" placeholder="Khách lẻ để trống" value="<%: Request.Form["memberPhone"] %>" />
                            </div>
                            <% if (CanDiscount) { %>
                            <div class="col-sm-6">
                                <label for="discount" class="form-label small fw-semibold mb-1">Giảm giá thêm (đ)</label>
                                <input id="discount" name="discount" class="form-control form-control-sm" type="number" min="0" step="1" value="<%: Request.Form["discount"] ?? "0" %>" />
                            </div>
                            <% } %>
                            <div class="col-12">
                                <label for="method" class="form-label small fw-semibold mb-1">Phương thức thanh toán</label>
                                <select id="method" name="method" class="form-select form-select-sm">
                                    <option value="TienMat">Tiền mặt</option>
                                    <option value="ChuyenKhoan" <%: Request.Form["method"] == "ChuyenKhoan" ? "selected" : "" %>>Chuyển khoản (QR)</option>
                                    <option value="KetHop" <%: Request.Form["method"] == "KetHop" ? "selected" : "" %>>Tiền mặt + QR</option>
                                </select>
                                <div id="mixedPanel" class="mt-2" hidden>
                                    <label class="form-label small fw-semibold" for="mixedCash">Tiền mặt đã nhận (đ)</label>
                                    <input id="mixedCash" name="mixedCash" type="number" min="1" step="1" class="form-control form-control-sm" value="<%: Request.Form["mixedCash"] %>" />
                                    <label class="small mt-2"><input type="checkbox" name="cashTaken" value="yes" /> Tôi đã nhận phần tiền mặt này</label>
                                    <p class="small text-muted mb-0">QR chỉ thu phần còn lại sau ưu đãi. Nếu hủy, trả lại tiền mặt trước.</p>
                                </div>
                            </div>
                        </div>

                        <% } %>
                        <!-- Tổng thanh toán highlight xanh lá nhạt như mockup 2 -->
                        <div class="rounded-3 px-3 py-2 my-2 d-flex justify-content-between align-items-center" style="background:#dff0e6;">
                            <span class="fw-bold text-dark">Tổng thanh toán</span>
                            <asp:Label ID="total" runat="server" CssClass="fw-bold fs-4 text-primary" />
                        </div>

                        <div class="row g-2 mt-1">
                            <div class="col-4">
                                <a href="GoiMonThanhToan.aspx" class="btn btn-outline-secondary btn-sm w-100 py-2 fw-semibold"><i class="bi bi-bookmark me-1"></i>Lưu tạm</a>
                            </div>
                            <div class="col-4">
                                <a href="VanHanh.aspx?tab=bar" class="btn btn-sm w-100 py-2 fw-semibold" style="background:#e6f0fc;color:#1d4ed8;border:1px solid #c5dcf9;"><i class="bi bi-bell me-1"></i>Pha chế</a>
                            </div>
                            <div class="col-4">
                                <asp:Button ID="checkout" runat="server" CssClass="btn btn-primary btn-sm w-100 py-2 fw-bold" Text="Thanh toán" OnClick="PreviewPayment" />
                            </div>
                        </div>
                    </div>
                </section>
            </div>
        </asp:Panel>

        <!-- LỊCH SỬ HÓA ĐƠN / ĐƠN HÀNG GẦN ĐÂY -->
        <% if (CanCollect) { %>
        <section id="invoiceHistory" class="moc-card p-3 mt-3">
            <div class="moc-card-header flex-wrap">
                <h2 class="moc-card-title"><i class="bi bi-clock-history me-2 text-primary"></i>Hóa đơn &amp; Đơn hàng gần đây</h2>
            </div>
            <div class="row g-2 align-items-end mb-3">
                <div class="col-md-4">
                    <label for="invoiceCode" class="form-label small fw-semibold">Mã hóa đơn</label>
                    <input id="invoiceCode" name="invoiceCode" class="form-control form-control-sm" maxlength="30" placeholder="Nhập mã hóa đơn..." value="<%: Request.Form["invoiceCode"] %>" />
                </div>
                <div class="col-md-4">
                    <label for="invoiceDate" class="form-label small fw-semibold">Ngày thanh toán</label>
                    <input id="invoiceDate" name="invoiceDate" class="form-control form-control-sm" type="date" value="<%: Request.Form["invoiceDate"] %>" />
                </div>
                <div class="col-md-4">
                    <asp:Button runat="server" CssClass="btn btn-sm btn-outline-primary" Text="Tra cứu hóa đơn" OnClick="SearchInvoices" />
                </div>
            </div>
            <div class="table-responsive">
                <asp:GridView ID="history" runat="server" AutoGenerateColumns="false" CssClass="table mb-0" EmptyDataText="Chưa có hóa đơn phù hợp.">
                    <Columns>
                        <asp:HyperLinkField DataTextField="MaHoaDon" DataNavigateUrlFields="MaHoaDon" DataNavigateUrlFormatString="GoiMonThanhToan.aspx?hoaDon={0}" HeaderText="Mã hóa đơn" />
                        <asp:BoundField DataField="NgayGioThanhToan" HeaderText="Thanh toán lúc" DataFormatString="{0:dd/MM/yyyy HH:mm}" />
                        <asp:BoundField DataField="PhuongThuc" HeaderText="Phương thức" />
                        <asp:BoundField DataField="TienPhaiTra" HeaderText="Đã thu" DataFormatString="{0:N0} đ" />
                    </Columns>
                </asp:GridView>
            </div>
        </section>

        <% } %>
        <!-- MODAL XÁC NHẬN THANH TOÁN (MOCKUP 6) -->
        <div class="modal fade" id="paymentModal" tabindex="-1" aria-labelledby="paymentHeading" aria-hidden="true">
            <div class="modal-dialog modal-dialog-centered">
                <div class="modal-content border-0 shadow rounded-4">
                    <div class="modal-header bg-primary text-white">
                        <h2 id="paymentHeading" class="h6 modal-title fw-bold text-white"><i class="bi bi-credit-card me-2"></i>Xác nhận thanh toán · Mộc Café</h2>
                        <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal" aria-label="Đóng"></button>
                    </div>
                    <div class="modal-body p-4">
                        <asp:Label ID="paymentSummary" runat="server" />
                        <div id="cashTender" class="mt-3">
                            <label for="received" class="form-label small fw-semibold">Số tiền khách đưa (đ, tùy chọn)</label>
                            <input id="received" name="received" type="number" min="0" step="1" class="form-control" placeholder="Ví dụ: 200000" oninput="showChange(this.value)" />
                            <div class="mt-2 p-2 rounded-3" style="background:#e9f6ed;">
                                <p class="mb-0 small fw-bold text-primary" id="cashChange" role="status">Nhập tiền khách đưa để tính tiền thối lại</p>
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer bg-light">
                        <button type="button" class="btn btn-sm btn-outline-secondary" data-bs-dismiss="modal">Quay lại</button>
                        <asp:Button ID="confirmPayment" runat="server" CssClass="btn btn-sm btn-primary px-3" Text="✓ Xác nhận thanh toán" OnClick="Pay" />
                    </div>
                </div>
            </div>
        </div>
    </asp:Panel>

    <!-- IN HÓA ĐƠN -->
    <asp:Panel ID="invoicePanel" runat="server" Visible="false">
        <section id="receipt" class="moc-card p-4 mx-auto" style="max-width: 680px;">
            <div class="d-flex align-items-center gap-3 mb-3 border-bottom pb-3">
                <div class="rounded-3 p-1" style="background:#2d6a4f;width:42px;height:42px;">
                    <img src="Content/moc-logo-v2.svg" width="34" height="34" alt="Mộc Café" />
                </div>
                <div>
                    <h1 class="h4 fw-bold mb-0">Hóa đơn Mộc Café</h1>
                    <asp:Label ID="invoiceTitle" runat="server" CssClass="small text-muted" />
                </div>
            </div>
            <asp:GridView ID="invoiceLines" runat="server" AutoGenerateColumns="false" CssClass="table">
                <Columns>
                    <asp:BoundField DataField="TenDoUong" HeaderText="Món" />
                    <asp:BoundField DataField="SoLuong" HeaderText="Số lượng" />
                    <asp:BoundField DataField="DonGiaTaiThoiDiemGoi" HeaderText="Đơn giá" DataFormatString="{0:N0} đ" />
                    <asp:BoundField DataField="ThanhTien" HeaderText="Thành tiền" DataFormatString="{0:N0} đ" />
                </Columns>
            </asp:GridView>
            <asp:Label ID="invoiceTotal" runat="server" CssClass="fw-bold fs-5 d-block mb-3 text-primary" />
            <div class="print-hide d-flex gap-2">
                <button type="button" class="btn btn-primary" onclick="window.print()"><i class="bi bi-printer me-1"></i>In hóa đơn</button>
                <% if (!string.IsNullOrEmpty(ParentOrder)) { %>
                <a href="GoiMonThanhToan.aspx?don=<%: Server.UrlEncode(ParentOrder) %>" class="btn btn-outline-primary">Về đơn gốc</a>
                <% } %>
                <a href="GoiMonThanhToan.aspx" class="btn btn-outline-primary">Về màn hình bán hàng</a>
            </div>
        </section>
    </asp:Panel>

    <% if (N9_QLCAFE.CafeDemo.Enabled) { %><script src="Scripts/qrcode.js"></script><% } %>
    <script>
        function watchQrPayment() {
            const modal = document.getElementById('paymentModal');
            const status = document.getElementById('qrStatus');
            if (!status) return;
            const url = 'SePayStatus.ashx?' + new URLSearchParams({
                don: status.dataset.order, code: status.dataset.code
            });
            const simulate = document.getElementById('simulateQr');
            if (simulate) {
                const qr = qrcode(0, 'M');
                qr.addData('MOC CAFE DEMO - ' + status.dataset.code + ' - ' + document.getElementById('paymentAmount').dataset.amount);
                qr.make();
                document.getElementById('demoQr').innerHTML = qr.createSvgTag({scalable:true, margin:3});
                simulate.onclick = async () => {
                    simulate.disabled = true;
                    try {
                        const info = await (await fetch('CafeOps.ashx?view=sales',{cache:'no-store'})).json();
                        const response = await fetch('CafeOps.ashx', {method:'POST',headers:{'X-Cafe':'1'},
                            body:new URLSearchParams({action:'demoQR',code:status.dataset.code,csrf:info.csrf})});
                        const result = await response.json();
                        if(!response.ok || !result.ok) throw Error(result.error || 'Không thể mô phỏng.');
                        simulate.textContent = 'Đã mô phỏng thành công';
                    } catch(e) {simulate.disabled=false;simulate.textContent=e.message;}
                };
            }
            const controller = new AbortController();
            let timer;
            modal.addEventListener('hide.bs.modal', () => {
                clearTimeout(timer);
                controller.abort();
            }, { once: true });
            function stop(message, success) {
                modal.querySelector('.qr-payment-image').hidden = true;
                status.className = 'mt-2 fw-semibold ' + (success ? 'text-success' : 'text-danger');
                status.textContent = message;
            }
            async function check() {
                try {
                    const response = await fetch(url, { cache: 'no-store', signal: controller.signal });
                    if (controller.signal.aborted) return;
                    if (response.status === 401 || response.status === 403)
                        return stop('Phiên đăng nhập đã hết. Đăng nhập lại để kiểm tra hóa đơn.');
                    if (!response.ok) throw new Error();
                    const data = await response.json();
                    if (controller.signal.aborted) return;
                    if (data.paid && data.invoice) {
                        stop('Đã nhận đủ tiền. Đang mở hóa đơn…', true);
                        timer = setTimeout(() => location.replace('GoiMonThanhToan.aspx?hoaDon=' +
                            encodeURIComponent(data.invoice)), 1000);
                        return;
                    }
                    if (data.status === 'HetHan')
                        return stop('QR đã hết hạn. Kiểm tra tiền vào trong Ca bán và trả lại tiền mặt nếu hủy thanh toán kết hợp.');
                    if (data.status !== 'ChoThanhToan')
                        return stop('Đơn hoặc mã QR đã thay đổi. Vui lòng kiểm tra lại đơn.');
                    status.textContent = simulate ? 'Chọn mô phỏng để kiểm tra luồng xác nhận tự động.' : 'Đang chờ tiền vào · Hóa đơn sẽ tự mở khi nhận đủ tiền.';
                } catch (e) {
                    if (controller.signal.aborted) return;
                    status.textContent = 'Chưa kiểm tra được giao dịch. Đang kết nối lại…';
                }
                timer = setTimeout(check, 3000);
            }
            check();
        }
        var currentCat = '';
        function normalizeVi(text) {
            return (text || '').toLocaleLowerCase('vi').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd');
        }
        function filterCategory(cat, btn) {
            currentCat = normalizeVi(cat);
            document.querySelectorAll('#posCatPills .filter-pill').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            filterMenu(document.getElementById('menuSearch').value);
        }
        function filterMenu(value) {
            const query = normalizeVi(value.trim());
            let count = 0;
            document.querySelectorAll('.pos-menu-item').forEach(item => {
                const matchSearch = normalizeVi(item.dataset.search).includes(query);
                const matchCat = !currentCat || normalizeVi(item.dataset.cat).includes(currentCat);
                item.hidden = !(matchSearch && matchCat);
                if (!item.hidden) count++;
            });
            document.getElementById('menuEmpty').hidden = count > 0;
        }
        function showChange(value) {
            const totalEl = document.getElementById('paymentAmount');
            if (!totalEl) return;
            const total = Number(totalEl.dataset.amount);
            const received = Number(value);
            const line = document.getElementById('cashChange');
            line.textContent = value === '' ? 'Nhập tiền khách đưa để tính tiền thối lại' : received < total
                ? 'Còn thiếu ' + (total - received).toLocaleString('vi-VN') + ' đ'
                : 'Tiền thối lại: ' + (received - total).toLocaleString('vi-VN') + ' đ';
        }
    </script>
</asp:Content>
