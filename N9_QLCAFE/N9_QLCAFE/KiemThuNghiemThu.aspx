<%@ Page Title="Cài đặt & Bảo trì Hệ thống" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="KiemThuNghiemThu.aspx.cs" Inherits="N9_QLCAFE.KiemThuNghiemThu" %>

<asp:Content ID="Content1" ContentPlaceHolderID="HeadContent" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <asp:Label ID="issueMessage" runat="server" Visible="false" CssClass="alert alert-info d-block" role="status" />

    <!-- HERO BANNER -->
    <section class="moc-banner">
        <div class="moc-banner-text">
            <div class="moc-banner-kicker">Cài đặt &amp; Bảo trì Hệ thống</div>
            <div class="moc-banner-title">Mộc Café 🌿</div>
            <p class="moc-banner-sub">Sao lưu cơ sở dữ liệu, kiểm soát quy tắc vận hành và ghi nhận sự cố kỹ thuật</p>
        </div>
        <div class="moc-banner-art">
            <img src="Content/moc-banner-art.png" alt="" />
        </div>
    </section>

    <div class="d-flex flex-wrap justify-content-end mb-3 gap-2">
        <button type="button" class="btn btn-outline-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalSaoLuu">
            <i class="bi bi-cloud-arrow-up me-1"></i>Sao lưu &amp; Phục hồi dữ liệu
        </button>
        <button type="button" class="btn btn-primary btn-sm" data-bs-toggle="modal" data-bs-target="#modalBaoLoi">
            <i class="bi bi-exclamation-circle me-1"></i>Ghi nhận sự cố / Báo lỗi
        </button>
    </div>

    <div class="row g-3 mb-4">
        <!-- CỘT TRÁI: TRẠNG THÁI HỆ THỐNG -->
        <div class="col-12 col-lg-6">
            <div class="moc-card h-100 overflow-hidden">
                <div class="card-header-custom">
                    <div>
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-shield-fill-check text-primary me-2"></i>Cấu hình &amp; Tiêu chuẩn Hệ thống</h6>
                        <small class="text-muted">Các cơ chế bảo vệ dữ liệu và hiệu năng đang được áp dụng</small>
                    </div>
                    <span class="status-pill status-success">Đang hoạt động</span>
                </div>
                <div class="table-responsive">
                    <table class="table mb-0">
                        <thead>
                            <tr>
                                <th>Hạng mục</th>
                                <th>Mô tả cơ chế</th>
                                <th class="text-end">Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td class="fw-semibold text-dark">Hiệu năng xử lý</td>
                                <td class="small text-muted">Truy vấn tối ưu, phản hồi nhanh tại quầy POS</td>
                                <td class="text-end"><span class="status-pill status-success">Ổn định</span></td>
                            </tr>
                            <tr>
                                <td class="fw-semibold text-dark">Bảo mật mật khẩu</td>
                                <td class="small text-muted">Mã hóa PBKDF2-SHA256 trước khi lưu trữ</td>
                                <td class="text-end"><span class="status-pill status-success">Đã bật</span></td>
                            </tr>
                            <tr>
                                <td class="fw-semibold text-dark">Phân quyền truy cập</td>
                                <td class="small text-muted">Kiểm soát theo vai trò Admin, Quản lý, Thu ngân, Nhân viên</td>
                                <td class="text-end"><span class="status-pill status-success">Đã bật</span></td>
                            </tr>
                            <tr>
                                <td class="fw-semibold text-dark">Độ chính xác hóa đơn</td>
                                <td class="small text-muted">Tính tiền, ưu đãi thành viên và doanh thu đồng bộ</td>
                                <td class="text-end"><span class="status-pill status-success">Hoạt động</span></td>
                            </tr>
                            <tr>
                                <td class="fw-semibold text-dark">Toàn vẹn dữ liệu</td>
                                <td class="small text-muted">Ràng buộc khóa ngoại và giao dịch an toàn trên SQL Server</td>
                                <td class="text-end"><span class="status-pill status-success">Hoạt động</span></td>
                            </tr>
                            <tr>
                                <td class="fw-semibold text-dark">Sao lưu &amp; Phục hồi</td>
                                <td class="small text-muted">Tạo bản sao lưu định kỳ và phục hồi nhanh khi cần</td>
                                <td class="text-end"><span class="status-pill status-info">Sẵn sàng</span></td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

        <!-- CỘT PHẢI: QUY TẮC NGHIỆP VỤ ĐANG ÁP DỤNG -->
        <div class="col-12 col-lg-6">
            <div class="moc-card h-100 overflow-hidden">
                <div class="card-header-custom">
                    <div>
                        <h6 class="fw-bold mb-0 text-dark"><i class="bi bi-sliders text-primary me-2"></i>Quy tắc Vận hành Quán</h6>
                        <small class="text-muted">Các ràng buộc tự động giúp hạn chế sai sót khi bán hàng</small>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="table mb-0">
                        <thead>
                            <tr>
                                <th>Quy tắc</th>
                                <th>Phân hệ</th>
                                <th class="text-end">Trạng thái</th>
                            </tr>
                        </thead>
                        <tbody>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark">Bảo toàn lịch sử món đã bán</div>
                                    <small class="text-muted">Tự động chuyển sang Ngừng kinh doanh thay vì xóa mất dữ liệu</small>
                                </td>
                                <td><span class="status-pill status-muted">Đồ uống</span></td>
                                <td class="text-end"><span class="status-pill status-success">Đang áp dụng</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark">Ẩn món hết hàng trên quầy POS</div>
                                    <small class="text-muted">Nhân viên không thể gọi nhầm món đang tạm hết</small>
                                </td>
                                <td><span class="status-pill status-muted">Gọi món</span></td>
                                <td class="text-end"><span class="status-pill status-success">Đang áp dụng</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark">Chống trùng lịch đặt bàn</div>
                                    <small class="text-muted">Kiểm tra bàn trống và cảnh báo bàn sắp có khách đặt trong 2 giờ</small>
                                </td>
                                <td><span class="status-pill status-muted">Đặt bàn</span></td>
                                <td class="text-end"><span class="status-pill status-success">Đang áp dụng</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark">Khóa xóa bàn đang phục vụ</div>
                                    <small class="text-muted">Không cho phép xóa bàn khi đang có đơn hàng chưa thanh toán</small>
                                </td>
                                <td><span class="status-pill status-muted">Quản lý bàn</span></td>
                                <td class="text-end"><span class="status-pill status-success">Đang áp dụng</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark">Lưu cố định đơn giá lúc gọi món</div>
                                    <small class="text-muted">Thay đổi giá menu không làm sai lệch hóa đơn đã lập trước đó</small>
                                </td>
                                <td><span class="status-pill status-muted">Hóa đơn</span></td>
                                <td class="text-end"><span class="status-pill status-success">Đang áp dụng</span></td>
                            </tr>
                            <tr>
                                <td>
                                    <div class="fw-semibold text-dark">Doanh thu tính trên hóa đơn hoàn tất</div>
                                    <small class="text-muted">Loại trừ đơn đang phục vụ hoặc đơn đã hủy khỏi báo cáo doanh thu</small>
                                </td>
                                <td><span class="status-pill status-muted">Thống kê</span></td>
                                <td class="text-end"><span class="status-pill status-success">Đang áp dụng</span></td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL SAO LƯU & PHỤC HỒI DỮ LIỆU (NF07) -->
    <div class="modal fade" id="modalSaoLuu" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header"><h2 class="modal-title h5">Sao lưu SQL Server</h2>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <asp:Button runat="server" Text="Tạo bản sao lưu" CssClass="btn btn-primary mb-3" OnClick="CreateBackup" />
                    <label for="backupId" class="form-label">Mã bản sao lưu</label>
                    <input id="backupId" name="backupId" class="form-control" maxlength="23" />
                    <p class="form-text">Phục hồi vào một cơ sở dữ liệu riêng để kiểm tra bản sao.</p>
                    <asp:Button runat="server" Text="Phục hồi bản sao" CssClass="btn btn-outline-primary" OnClick="RestoreBackup" />
                </div>
            </div>
        </div>
    </div>
    <div class="modal fade" id="modalBaoLoi" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content">
                <div class="modal-header"><h2 class="modal-title h5">Phiếu báo lỗi</h2>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Đóng"></button>
                </div>
                <div class="modal-body">
                    <label for="issueArea" class="form-label">Phân hệ</label>
                    <select id="issueArea" name="issueArea" class="form-select mb-3">
                        <option value="sanpham">Đồ uống</option><option value="datban">Bàn và đặt bàn</option>
                        <option value="pos">POS và hóa đơn</option><option value="hethong">Tài khoản và báo cáo</option>
                    </select>
                    <label for="issueTitle" class="form-label">Tiêu đề</label>
                    <input id="issueTitle" name="issueTitle" class="form-control mb-3" maxlength="160" />
                    <label for="issueSeverity" class="form-label">Mức độ ưu tiên</label>
                    <select id="issueSeverity" name="issueSeverity" class="form-select mb-3">
                        <option value="cao">Cao</option><option value="trungbinh" selected>Trung bình</option><option value="thap">Thấp</option>
                    </select>
                    <label for="issueDetails" class="form-label">Các bước tái hiện và kết quả mong đợi</label>
                    <textarea id="issueDetails" name="issueDetails" class="form-control mb-3" rows="4" maxlength="4000"></textarea>
                    <asp:Button runat="server" Text="Lưu phiếu báo lỗi" CssClass="btn btn-primary" OnClick="SaveIssue" />
                </div>
            </div>
        </div>
    </div>
</asp:Content>

