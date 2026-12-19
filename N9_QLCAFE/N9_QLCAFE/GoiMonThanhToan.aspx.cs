using System;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Configuration;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using static N9_QLCAFE.CafeData;

namespace N9_QLCAFE
{
    public partial class GoiMonThanhToan : Page
    {
        private static string QrBank => ConfigurationManager.AppSettings["CafeQrBank"] ?? "";
        private static string QrAccount => ConfigurationManager.AppSettings["CafeQrAccount"] ?? "";
        private static string QrSubAccount => ConfigurationManager.AppSettings["CafeQrSubAccount"] ?? "";
        private static string QrHolder => ConfigurationManager.AppSettings["CafeQrAccountHolder"] ?? "";
        private bool preserveLineEdits;
        protected string ParentOrder { get; private set; }
        protected bool ShiftOpen {get;private set;}
        protected bool CanCollect => ((SiteMaster)Master).CanCollect;
        protected bool CanDiscount => ((SiteMaster)Master).CanManageBusiness;

        private const string ReadLines = @"SELECT c.DongId,c.MaDoUong,d.TenDoUong+c.TuyChon TenDoUong,c.SoLuong,c.DonGiaTaiThoiDiemGoi,
            c.GhiChuMon,c.ThanhTien FROM chitietdonhang c JOIN douong d ON d.MaDoUong=c.MaDoUong
            WHERE c.MaDonHang=@id ORDER BY d.TenDoUong";

        protected void Page_Load(object sender, EventArgs e)
        {
            ShiftOpen = CanCollect && Query("SELECT 1 FROM CaBan WHERE NV=@nv AND Dong IS NULL",Arg("@nv",Session["MaNhanVien"])).Rows.Count==1;
            if (IsPostBack)
                return;
            string invoice = CanCollect ? Request.QueryString["hoaDon"] : null;
            if (!string.IsNullOrEmpty(invoice))
                LoadInvoice(invoice);
            else
            {
                string selected = Request.QueryString["don"];
                int table;
                if (int.TryParse(Request.QueryString["maban"], out table))
                {
                    var matches = Query("SELECT MaDonHang FROM donhang WHERE MaBan=@table AND TrangThaiDon='DangPhucVu'", Arg("@table", table));
                    if (matches.Rows.Count > 0)
                        selected = (string)matches.Rows[0][0];
                }
                LoadOrders(selected);
                if (table > 0 && tables.Items.FindByValue(table.ToString()) != null)
                {
                    tables.SelectedValue = table.ToString();
                    openSelected.Visible = selected == null;
                }
                SearchInvoices(this, EventArgs.Empty);
            }
        }

        private void LoadOrders(string selected)
        {
            Bind(tables, Query(@"SELECT b.MaBan,k.TenKhuVuc+N' · '+b.TenBan+
                CASE WHEN EXISTS (SELECT 1 FROM donhang d WHERE d.MaBan=b.MaBan AND d.TrangThaiDon='DangPhucVu')
                    OR b.TrangThai='DangPhucVu' THEN N' — Đang phục vụ' ELSE N' — Trống' END AS TenBan
                FROM banan b JOIN khuvuc k ON k.MaKhuVuc=b.MaKhuVuc
                WHERE b.TrangThai IN ('Trong','DangPhucVu')
                AND (b.TrangThai='DangPhucVu' OR NOT EXISTS
                    (SELECT 1 FROM datban r WHERE r.MaBan=b.MaBan AND r.TrangThaiDat='DaXacNhan'
                    AND r.NgayGioDenDuKien BETWEEN GETDATE() AND DATEADD(hour,2,GETDATE())))
                ORDER BY k.TenKhuVuc,b.TenBan"), "MaBan", "TenBan", "Chọn bàn");
            Bind(orders, Query(@"SELECT d.MaDonHang,d.MaDonHang+N' · '+ISNULL(b.TenBan,N'Mang đi') AS TenDon
                FROM donhang d LEFT JOIN banan b ON b.MaBan=d.MaBan WHERE d.TrangThaiDon='DangPhucVu'
                ORDER BY d.ThoiGianTao DESC"), "MaDonHang", "TenDon", "Chọn đơn đang phục vụ");
            if (selected != null && orders.Items.FindByValue(selected) != null)
                orders.SelectedValue = selected;
            menu.DataSource = Query("SELECT * FROM CafeMenu ORDER BY TenDanhMuc,TenDoUong");
            menu.DataBind();
        }

        private static void Bind(DropDownList list, DataTable rows, string value, string label, string placeholder)
        {
            list.DataValueField = value;
            list.DataTextField = label;
            list.DataSource = rows;
            list.DataBind();
            list.Items.Insert(0, new ListItem(placeholder, ""));
        }

        protected void SelectOrder(object sender, EventArgs e)
        {
            var active = Query(@"SELECT d.MaDonHang,d.MaBan,d.ThoiGianTao,d.DonGoc,ISNULL(b.TenBan,N'Mang đi')+IIF(d.DonGoc IS NULL,N'',N' · Phần riêng') AS TenBan
                FROM donhang d LEFT JOIN donhang g ON g.MaDonHang=d.DonGoc LEFT JOIN banan b ON b.MaBan=COALESCE(d.MaBan,g.MaBan)
                WHERE d.MaDonHang=@id AND d.TrangThaiDon='DangPhucVu'", Arg("@id", orders.SelectedValue));
            bool selected = active.Rows.Count == 1;
            servicePanel.Visible = selected;
            emptyOrder.Visible = !selected;
            if (!selected)
                return;
            openSelected.Visible = false;

            var order = active.Rows[0];
            tableTitle.Text = Server.HtmlEncode((string)order["TenBan"]);
            orderCaption.Text = string.Format("Mở lúc {0:HH:mm dd/MM/yyyy}", order["ThoiGianTao"]);
            string table = Convert.ToString(order["MaBan"]);
            if (tables.Items.FindByValue(table) != null)
                tables.SelectedValue = table;
            var rows = Query(ReadLines, Arg("@id", orders.SelectedValue));
            if (!preserveLineEdits)
            {
                lines.DataSource = rows;
                lines.DataBind();
            }
            total.Text = rows.AsEnumerable().Sum(row => row.Field<decimal>("ThanhTien")).ToString("N0") + " đ";
            checkout.Visible = CanCollect;
            checkout.Enabled = rows.Rows.Count > 0;
            cancelEmpty.Visible = rows.Rows.Count == 0;
        }

        protected void CreateOrder(object sender, EventArgs e)
        {
            if (HasPendingLineEdits())
            {
                Show("Nhấn Lưu ở dòng món vừa sửa trước khi chuyển bàn.");
                return;
            }
            int table;
            if (!int.TryParse(tables.SelectedValue, out table))
            {
                Response.Redirect("GoiMonThanhToan.aspx");
                return;
            }
            Run(delegate
            {
                string id = OpenTableOrder(table, (string)Session["MaNhanVien"]);
                Response.Redirect("GoiMonThanhToan.aspx?don=" + id);
            });
        }

        protected void ChangeLine(object sender, GridViewCommandEventArgs e)
        {
            var row = (GridViewRow)((Control)e.CommandSource).NamingContainer;
            int lineId = (int)lines.DataKeys[row.RowIndex].Value;
            int quantity = 0;
            string note = ((TextBox)row.FindControl("lineNote")).Text;
            bool remove = e.CommandName == "RemoveLine";
            string reason = (Request.Form["removeReason"] ?? "").Trim();
            if ((remove || (int.TryParse(((TextBox)row.FindControl("lineQuantity")).Text,out quantity) &&
                quantity<Convert.ToInt32(lines.DataKeys[row.RowIndex].Values["SoLuong"]))) &&
                (reason.Length==0 || reason.Length>250))
            { Show("Hãy nhập lý do khi giảm số lượng hoặc hủy món."); return; }
            if (!remove && (!ValidQuantity(((TextBox)row.FindControl("lineQuantity")).Text, out quantity) || note.Length > 255))
            {
                Show("Số lượng phải từ 1 đến 999 và ghi chú tối đa 255 ký tự.");
                return;
            }

            Run(delegate
            {
                Execute(@"SET XACT_ABORT ON; BEGIN TRAN;
                    IF NOT EXISTS (SELECT 1 FROM donhang WITH (UPDLOCK,HOLDLOCK) WHERE MaDonHang=@id AND TrangThaiDon='DangPhucVu')
                        THROW 50001,N'Đơn đã đóng hoặc không còn tồn tại.',1;
                    EXEC sys.sp_set_session_context @key=N'reason', @value=@reason;
                    IF @remove=1 DELETE chitietdonhang WHERE MaDonHang=@id AND DongId=@line
                        AND SoLuong=@oldQty AND ISNULL(GhiChuMon,N'')=@oldNote;
                    ELSE UPDATE chitietdonhang SET SoLuong=@qty,ThanhTien=@qty*DonGiaTaiThoiDiemGoi,GhiChuMon=@note
                        WHERE MaDonHang=@id AND DongId=@line AND SoLuong=@oldQty AND ISNULL(GhiChuMon,N'')=@oldNote;
                    IF @@ROWCOUNT=0 THROW 50001,N'Món vừa được thay đổi trên thiết bị khác. Hãy tải lại đơn.',1;
                    UPDATE thanhtoanqr SET TrangThai='DaHuy' WHERE MaDonHang=@id AND TrangThai='ChoThanhToan';
                    COMMIT;", Arg("@id", orders.SelectedValue), Arg("@line", lineId), Arg("@remove", remove), Arg("@reason",reason),
                    Arg("@qty", quantity), Arg("@note", note),
                    Arg("@oldQty", lines.DataKeys[row.RowIndex].Values["SoLuong"]),
                    Arg("@oldNote", Convert.ToString(lines.DataKeys[row.RowIndex].Values["GhiChuMon"])));
                SelectOrder(this, EventArgs.Empty);
            });
        }

        protected void Pay(object sender, EventArgs e)
        {
            if (!CanCollect) return;
            string previewOrder = ViewState["PaymentOrder"] as string;
            if (previewOrder == null || previewOrder != orders.SelectedValue)
            {
                Show("Hãy kiểm tra thanh toán trước khi hoàn tất.");
                return;
            }
            string method = (string)ViewState["PaymentMethod"];
            if (method != "TienMat")
            {
                Show("Chỉ hệ thống mới có thể xác nhận chuyển khoản sau khi nhận được thông báo từ SePay.");
                return;
            }
            string phone = (string)ViewState["PaymentPhone"];
            decimal discount = (decimal)ViewState["PaymentDiscount"];
            if (discount > 0 && !CanDiscount) { Show("Bạn không còn quyền giảm giá."); return; }
            decimal expectedSubtotal = (decimal)ViewState["PaymentSubtotal"];
            decimal expectedSaving = (decimal)ViewState["PaymentSaving"];
            string expectedTable = (string)ViewState["PaymentTable"];
            decimal received;
            string tender = Request.Form["received"] ?? "";
            if (method == "TienMat" && tender != "" &&
                (!decimal.TryParse(tender, NumberStyles.None, CultureInfo.InvariantCulture, out received) ||
                 received < expectedSubtotal - expectedSaving))
            {
                Show("Tiền khách đưa chưa đủ. Hãy kiểm tra thanh toán lại.");
                return;
            }
            string invoice = NewCode("HD");
            Run(delegate
            {
                Execute(@"SET XACT_ABORT ON; BEGIN TRAN;
                    DECLARE @table int,@total decimal(18,2),@rate decimal(4,2)=0;
                    SELECT @table=MaBan FROM donhang WHERE MaDonHang=@id;
                    IF @table IS NOT NULL SELECT MaBan FROM banan WITH (UPDLOCK,HOLDLOCK) WHERE MaBan=@table;
                    IF NOT EXISTS (SELECT 1 FROM donhang WITH (UPDLOCK,HOLDLOCK) WHERE MaDonHang=@id AND TrangThaiDon='DangPhucVu'
                        AND (MaBan=@table OR (MaBan IS NULL AND @table IS NULL))
                        AND ISNULL(CONVERT(varchar(12),MaBan),'')=@expectedTable)
                        THROW 50001,N'Đơn đã đóng hoặc vừa chuyển bàn. Hãy tải lại.',1;
                    SELECT @total=SUM(ThanhTien) FROM chitietdonhang WHERE MaDonHang=@id;
                    IF @total IS NULL THROW 50001,N'Đơn chưa có món.',1;
                    IF @phone<>'' BEGIN
                        SELECT @rate=CASE HangThanhVien WHEN 'VIP' THEN 0.10 ELSE 0 END
                        FROM khachhang WHERE SoDienThoai=@phone;
                        IF @@ROWCOUNT=0 THROW 50001,N'Không tìm thấy thành viên theo số điện thoại.',1;
                    END;
                    DECLARE @saving decimal(18,2)=ROUND(@total*@rate,2)+@discount;
                    IF @saving>@total THROW 50001,N'Giảm giá vượt tiền món.',1;
                    IF @total<>@expectedSubtotal OR @saving<>@expectedSaving
                        THROW 50001,N'Đơn hoặc ưu đãi vừa thay đổi. Vui lòng kiểm tra thanh toán lại.',1;
                    IF EXISTS(SELECT 1 FROM thanhtoanqr WITH(UPDLOCK,HOLDLOCK) WHERE MaDonHang=@id AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0))
                        THROW 50001,N'Có QR chờ thanh toán. Kiểm tra tiền vào và hủy QR trong Ca bán trước khi thu tiền mặt.',1;
                    IF EXISTS(SELECT 1 FROM GoiTuBan WHERE Don=@id AND TrangThai=0)
                        THROW 50001,N'Còn phiếu QR chờ duyệt tại quầy pha chế.',1;
                    DECLARE @ca int=(SELECT Id FROM CaBan WITH(UPDLOCK,HOLDLOCK) WHERE NV=@employee AND Dong IS NULL);
                    IF @ca IS NULL THROW 50001,N'Hãy mở lại ca trước khi thanh toán.',1;
                    INSERT hoadon (CaId,MaHoaDon,NgayGioThanhToan,TongTienMon,GiamGia,TienPhaiTra,PhuongThucThanhToan,MaDonHang,MaNhanVienThuNgan)
                        VALUES (@ca,@invoice,GETDATE(),@total,@saving,@total-@saving,'TienMat',@id,@employee);
                    UPDATE thanhtoanqr SET TrangThai='DaHuy' WHERE MaDonHang=@id AND TrangThai='ChoThanhToan';
                    UPDATE donhang SET TrangThaiDon='DaThanhToan' WHERE MaDonHang=@id;
                    UPDATE banan SET TrangThai='Trong' WHERE MaBan=@table;
                    COMMIT;", Arg("@id", orders.SelectedValue), Arg("@phone", phone), Arg("@discount", discount),
                    Arg("@invoice", invoice), Arg("@employee", Session["MaNhanVien"]),
                    Arg("@expectedSubtotal", expectedSubtotal), Arg("@expectedSaving", expectedSaving),
                    Arg("@expectedTable", expectedTable));
                Response.Redirect("GoiMonThanhToan.aspx?hoaDon=" + invoice);
            });
        }

        protected void SearchInvoices(object sender, EventArgs e)
        {
            if (!CanCollect) return;
            if (HasPendingLineEdits())
            {
                Show("Nhấn Lưu ở dòng món vừa sửa trước khi tra cứu hóa đơn.");
                return;
            }
            string code = (Request.Form["invoiceCode"] ?? "").Trim();
            string dateInput = Request.Form["invoiceDate"] ?? "";
            DateTime date;
            bool validDate = DateTime.TryParseExact(dateInput, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out date);
            if (dateInput.Length > 0 && (!validDate || date.Year < 1753 || date.Year > 9998))
            {
                Show("Ngày tra cứu không hợp lệ.");
                return;
            }
            history.DataSource = Query(@"SELECT TOP 200 MaHoaDon,NgayGioThanhToan,TienPhaiTra,
                CASE PhuongThucThanhToan WHEN 'TienMat' THEN N'Tiền mặt' WHEN 'ChuyenKhoan' THEN N'Chuyển khoản' WHEN 'KetHop' THEN N'Tiền mặt + QR' END + CASE WHEN EXISTS (SELECT 1 FROM SoQuy WHERE HoaDon=hoadon.MaHoaDon) THEN N' · Đã hoàn' ELSE N'' END AS PhuongThuc
                FROM hoadon WHERE (@code='' OR MaHoaDon=@code)
                AND (@date IS NULL OR (NgayGioThanhToan>=@date AND NgayGioThanhToan<DATEADD(day,1,@date)))
                ORDER BY NgayGioThanhToan DESC", Arg("@code", code),
                new SqlParameter("@date", SqlDbType.Date) { Value = dateInput.Length == 0 ? (object)DBNull.Value : date });
            history.DataBind();
        }

        private void LoadInvoice(string code)
        {
            var rows = Query(@"SELECT h.*,n.HoTen,(SELECT DonGoc FROM donhang WHERE MaDonHang=h.MaDonHang) DonGoc,(SELECT MAX(Ngay) FROM SoQuy WHERE HoaDon=h.MaHoaDon) AS HoanLuc FROM hoadon h JOIN nhanvien n ON n.MaNhanVien=h.MaNhanVienThuNgan
                WHERE h.MaHoaDon=@code", Arg("@code", code));
            orderPanel.Visible = false;
            if (rows.Rows.Count == 0)
            {
                Response.StatusCode = 404;
                Show("Không tìm thấy hóa đơn.");
                return;
            }
            var invoice = rows.Rows[0];
            ParentOrder = Convert.ToString(invoice["DonGoc"]);
            invoicePanel.Visible = true;
            invoiceTitle.Text = Server.HtmlEncode(string.Format("{0} · {1:dd/MM/yyyy HH:mm} · {2} · {3}", invoice["MaHoaDon"],
                invoice["NgayGioThanhToan"], invoice["HoTen"], (string)invoice["PhuongThucThanhToan"] == "TienMat" ? "Tiền mặt" : (string)invoice["PhuongThucThanhToan"]=="KetHop" ? "Tiền mặt + QR" : "Chuyển khoản"));
            invoiceLines.DataSource = Query(ReadLines, Arg("@id", invoice["MaDonHang"]));
            invoiceLines.DataBind();
            invoiceTotal.Text = string.Format("Tiền món {0:N0} đ · Giảm {1:N0} đ · Đã thu {2:N0} đ",
                invoice["TongTienMon"], invoice["GiamGia"], invoice["TienPhaiTra"]);
            if ((string)invoice["PhuongThucThanhToan"]=="KetHop")
                invoiceTotal.Text += string.Format("<br/>Tiền mặt {0:N0} đ · QR {1:N0} đ",invoice["TienMatGop"],(decimal)invoice["TienPhaiTra"]-(decimal)invoice["TienMatGop"]);
            if (!invoice.IsNull("HoanLuc")) invoiceTotal.Text += string.Format(" · ĐÃ HOÀN TOÀN BỘ ngày {0:dd/MM/yyyy HH:mm}", invoice["HoanLuc"]);
        }

        protected string ProductImage(object filename)
        {
            string name = System.IO.Path.GetFileName(Convert.ToString(filename));
            return string.IsNullOrWhiteSpace(name) ? ResolveUrl("~/Content/moc-logo-v2.svg")
                : ResolveUrl("~/Hinhanh/") + Uri.EscapeDataString(name);
        }

        protected override void OnPreRender(EventArgs e)
        {
            if (orderPanel.Visible)
                SelectOrder(this, EventArgs.Empty);
            base.OnPreRender(e);
        }

        protected void CancelEmptyOrder(object sender, EventArgs e)
        {
            string selected = orders.SelectedValue;
            Run(delegate
            {
                Execute(@"SET XACT_ABORT ON; BEGIN TRAN;
                    DECLARE @table int;
                    SELECT @table=MaBan FROM donhang WHERE MaDonHang=@id;
                    IF @table IS NOT NULL SELECT MaBan FROM banan WITH (UPDLOCK,HOLDLOCK) WHERE MaBan=@table;
                    IF NOT EXISTS (SELECT 1 FROM donhang WITH (UPDLOCK,HOLDLOCK)
                        WHERE MaDonHang=@id AND TrangThaiDon='DangPhucVu'
                        AND (MaBan=@table OR (MaBan IS NULL AND @table IS NULL)))
                        THROW 50001,N'Đơn đã thay đổi. Hãy tải lại.',1;
                    IF EXISTS (SELECT 1 FROM chitietdonhang WHERE MaDonHang=@id)
                        THROW 50001,N'Đơn đã có món. Hãy kiểm tra lại trước khi đóng bàn.',1;
                    IF EXISTS(SELECT 1 FROM donhang WHERE DonGoc=@id AND TrangThaiDon='DangPhucVu')
                       OR EXISTS(SELECT 1 FROM GoiTuBan WHERE Don=@id AND TrangThai=0)
                       OR EXISTS(SELECT 1 FROM thanhtoanqr WHERE MaDonHang=@id AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0))
                        THROW 50001,N'Còn phiếu gọi món, QR hoặc hóa đơn riêng đang mở.',1;
                    UPDATE donhang SET TrangThaiDon='DaHuy' WHERE MaDonHang=@id;
                    UPDATE banan SET TrangThai='Trong' WHERE MaBan=@table;
                    COMMIT;", Arg("@id", selected));
                Response.Redirect("BanVaDatBan.aspx");
            });
        }

        protected void PreviewPayment(object sender, EventArgs e)
        {
            if (!CanCollect) return;
            ViewState.Remove("PaymentOrder");
            if (Query("SELECT Id FROM CaBan WHERE NV=@nv AND Dong IS NULL",Arg("@nv",Session["MaNhanVien"])).Rows.Count==0)
            { Show("Mở ca trong Ca bán & Sổ quỹ trước khi nhận tiền."); return; }
            string method = Request.Form["method"];
            string phone = (Request.Form["memberPhone"] ?? "").Trim();
            decimal discount;
            string discountInput = Request.Form["discount"];
            if (string.IsNullOrWhiteSpace(discountInput))
                discountInput = "0";
            if (orders.SelectedValue == "" || phone.Length > 15 ||
                !decimal.TryParse(discountInput, NumberStyles.None, CultureInfo.InvariantCulture, out discount) ||
                discount < 0 || discount > 9999999999999999m || (discount > 0 && !CanDiscount) ||
                (method != "TienMat" && method != "ChuyenKhoan" && method != "KetHop"))
            {
                Show("Kiểm tra bàn, mức giảm giá và phương thức thanh toán.");
                return;
            }

            var rows = Query(ReadLines, Arg("@id", orders.SelectedValue));
            if (rows.Rows.Count == 0)
            {
                Show("Hãy thêm ít nhất một món trước khi thanh toán.");
                return;
            }
            if (HasPendingLineEdits())
            {
                Show("Bạn vừa sửa món. Nhấn Lưu ở dòng món trước khi thanh toán.");
                return;
            }

            if (Query("SELECT 1 FROM donhang WHERE DonGoc=@id AND TrangThaiDon='DangPhucVu'",Arg("@id",orders.SelectedValue)).Rows.Count>0)
            { Show("Hãy thanh toán hoặc nhập lại các phần riêng trước khi đóng bàn."); return; }
            decimal subtotal = rows.AsEnumerable().Sum(row => row.Field<decimal>("ThanhTien"));
            var active = Query(@"SELECT d.MaBan,d.DonGoc,ISNULL(b.TenBan,N'Mang đi')+IIF(d.DonGoc IS NULL,N'',N' · Phần riêng') AS TenBan
                FROM donhang d LEFT JOIN donhang g ON g.MaDonHang=d.DonGoc LEFT JOIN banan b ON b.MaBan=COALESCE(d.MaBan,g.MaBan)
                WHERE d.MaDonHang=@id AND d.TrangThaiDon='DangPhucVu'", Arg("@id", orders.SelectedValue));
            if (active.Rows.Count != 1)
            {
                Show("Đơn đã đóng. Hãy chọn bàn khác để tiếp tục.");
                return;
            }
            tableTitle.Text = Server.HtmlEncode((string)active.Rows[0]["TenBan"]);
            decimal rate = 0;
            string customerName = "Khách lẻ";
            if (phone != "")
            {
                var members = Query("SELECT TenKhachHang,HangThanhVien FROM khachhang WHERE SoDienThoai=@phone", Arg("@phone", phone));
                if (members.Rows.Count != 1)
                {
                    Show("Không tìm thấy thành viên. Kiểm tra SĐT hoặc để trống để bán cho khách lẻ.");
                    return;
                }
                customerName = (string)members.Rows[0]["TenKhachHang"];
                if (Convert.ToString(members.Rows[0]["HangThanhVien"]) == "VIP")
                    rate = 0.10m;
            }
            decimal saving = Math.Round(subtotal * rate, 2, MidpointRounding.AwayFromZero) + discount;
            if (saving > subtotal)
            {
                Show("Tổng giảm giá vượt tiền món.");
                return;
            }
            decimal cash=0;
            if (method=="KetHop" && (Request.Form["cashTaken"]!="yes" ||
                !decimal.TryParse(Request.Form["mixedCash"],NumberStyles.None,CultureInfo.InvariantCulture,out cash) ||
                cash<=0 || cash>=subtotal-saving))
            { Show("Xác nhận đã nhận tiền mặt và nhập số tiền nhỏ hơn tổng sau giảm giá."); return; }
            ViewState["PaymentOrder"] = orders.SelectedValue;
            ViewState["PaymentSubtotal"] = subtotal;
            ViewState["PaymentSaving"] = saving;
            ViewState["PaymentPhone"] = phone;
            ViewState["PaymentDiscount"] = discount;
            ViewState["PaymentMethod"] = method;
            ViewState["PaymentTable"] = Convert.ToString(active.Rows[0]["MaBan"]);
            string amount = (subtotal - saving).ToString(CultureInfo.InvariantCulture);
            string methodName = method == "TienMat" ? "Tiền mặt" : method=="KetHop" ? "Tiền mặt + QR" : "Chuyển khoản";
            string transferCode = "";
            if (method != "TienMat")
            {
                if (!CafeDemo.Enabled && (string.IsNullOrWhiteSpace(QrAccount) || QrAccount=="DEMO" || string.IsNullOrWhiteSpace(QrBank) || QrBank=="DEMO"))
                { Show("Chưa cấu hình tài khoản nhận tiền. Hãy kiểm tra cài đặt QR."); return; }
                if (subtotal <= saving || decimal.Truncate(subtotal - saving) != subtotal - saving)
                {
                    Show("Số tiền chuyển khoản phải là số nguyên dương tính theo đồng.");
                    return;
                }
                amount = (subtotal - saving - cash).ToString("0", CultureInfo.InvariantCulture);
                Run(() => transferCode = EnsureQrPayment(orders.SelectedValue, subtotal, saving, cash, phone,
                    Convert.ToString(Session["MaNhanVien"]), active.Rows[0]["MaBan"]));
                if (string.IsNullOrEmpty(transferCode)) return;
            }
            confirmPayment.Visible = method == "TienMat";
            paymentSummary.Text = "<p class='fw-bold'>" + Server.HtmlEncode(Server.HtmlDecode(tableTitle.Text)) + "</p>" +
                "<p>" + Server.HtmlEncode(customerName) + " · " + methodName + "</p>" +
                "<p>Tiền món <strong class='float-end'>" + subtotal.ToString("N0") + " đ</strong></p>" +
                "<p>Giảm thành viên <strong class='float-end'>" + (saving-discount).ToString("N0") + " đ</strong></p>" +
                "<p>Giảm thêm <strong class='float-end'>" + discount.ToString("N0") + " đ</strong></p>" +
                (cash>0 ? "<p>Đã nhận tiền mặt <strong class='float-end'>"+cash.ToString("N0")+" đ</strong></p>" : "") +
                "<p id='paymentAmount' data-amount='" + amount + "' class='border-top pt-3 fs-5 fw-bold'>" + (cash>0 ? "Còn thu qua QR " : "Cần thu ") +
                "<span class='float-end'>" + (subtotal-saving-cash).ToString("N0") + " đ</span></p>" +
                (method == "TienMat" ? "<p class='small text-muted mb-0'>Chỉ xác nhận khi đã nhận đủ tiền mặt.</p>" : "");
            if (method != "TienMat")
            {
                string recipient = string.IsNullOrWhiteSpace(QrSubAccount) ? QrAccount : QrSubAccount;
                string qrUrl = "https://qr.sepay.vn/img?acc=" + HttpUtility.UrlEncode(recipient) +
                    "&bank=" + HttpUtility.UrlEncode(QrBank) +
                    "&amount=" + HttpUtility.UrlEncode(amount) +
                    "&des=" + HttpUtility.UrlEncode(transferCode) + "&template=qronly";
                paymentSummary.Text += "<div class='qr-payment-box text-center mt-3 p-3 rounded-3'>" +
                    (CafeDemo.Enabled ?
                    "<div id='demoQr' class='qr-payment-image mx-auto'></div><p class='small mt-2'>QR thử nghiệm · Không dùng ứng dụng ngân hàng</p>" +
                    "<button type='button' class='btn btn-primary' id='simulateQr'>Mô phỏng nhận tiền QR</button>" :
                    "<img src='" + HttpUtility.HtmlAttributeEncode(qrUrl) + "' class='qr-payment-image' alt='Mã QR thanh toán SePay' loading='eager' />" +
                    "<div class='small mt-2'><strong>Quét QR bằng ứng dụng ngân hàng</strong></div>" +
                    "<div class='small text-muted'>Ngân hàng: " + Server.HtmlEncode(QrBank) + " · Người nhận: " + Server.HtmlEncode(QrHolder) + "</div>" +
                    "<div class='small text-muted'>Tài khoản nhận: " + Server.HtmlEncode(recipient) + "</div>") +
                    "<div class='small fw-bold text-primary mt-1'>Nội dung: " + Server.HtmlEncode(transferCode) + "</div>" +
                    "<div id='qrStatus' role='status' class='small fw-semibold mt-2' data-order='" +
                    HttpUtility.HtmlAttributeEncode(orders.SelectedValue) + "' data-code='" + transferCode +
                    "'>Đang chờ SePay xác nhận…</div>" +
                    "</div>";
            }
            ClientScript.RegisterStartupScript(GetType(), "paymentPreview",
                "document.getElementById('cashTender').hidden=" + (method != "TienMat" ? "true" : "false") +
                ";new bootstrap.Modal(document.getElementById('paymentModal')).show();" +
                (method != "TienMat" ? "watchQrPayment();" : ""), true);
        }

        private static bool ValidQuantity(string input, out int quantity)
        {
            return int.TryParse(input, out quantity) && quantity >= 1 && quantity <= 999;
        }

        private static string EnsureQrPayment(string orderId, decimal subtotal, decimal saving, decimal cash, string phone,
            string employee, object table)
        {
            // Serialize previews with edits and checkout. Only reuse a still-valid, identical request.
            var result = Query(@"SET XACT_ABORT ON; BEGIN TRAN;
                IF NOT EXISTS (SELECT 1 FROM donhang WITH (UPDLOCK,HOLDLOCK)
                    WHERE MaDonHang=@id AND TrangThaiDon='DangPhucVu' AND (MaBan=@table OR (MaBan IS NULL AND @table IS NULL)))
                    OR ISNULL((SELECT SUM(ThanhTien) FROM chitietdonhang WITH (HOLDLOCK) WHERE MaDonHang=@id),0)<>@subtotal
                    OR EXISTS (SELECT 1 FROM hoadon WHERE MaDonHang=@id)
                    THROW 50001,N'Đơn vừa thay đổi. Hãy tải lại đơn.',1;
                IF EXISTS(SELECT 1 FROM GoiTuBan WHERE Don=@id AND TrangThai=0)
                    THROW 50001,N'Còn phiếu QR chờ duyệt tại quầy pha chế.',1;
                DECLARE @ca int=(SELECT Id FROM CaBan WITH(UPDLOCK,HOLDLOCK) WHERE NV=@employee AND Dong IS NULL);
                IF @ca IS NULL THROW 50001,N'Hãy mở ca trước khi nhận tiền.',1;
                IF EXISTS(SELECT 1 FROM donhang WITH(UPDLOCK,HOLDLOCK) WHERE DonGoc=@id AND TrangThaiDon='DangPhucVu')
                    THROW 50001,N'Còn hóa đơn riêng chưa thanh toán.',1;
                DECLARE @previous varchar(40);
                SELECT @previous=MaThamChieuThanhToan FROM thanhtoanqr WITH (UPDLOCK,HOLDLOCK)
                    WHERE MaDonHang=@id AND TrangThai='ChoThanhToan' AND HanThanhToan>GETDATE()
                    AND CaId=@ca AND TienMatGop=@cash AND TongTienMon=@subtotal AND GiamGia=@saving AND TienPhaiTra=@payable
                    AND ISNULL(SoDienThoai,'')=@phone AND MaNhanVien=@employee
                    AND (MaBan=@table OR (MaBan IS NULL AND @table IS NULL))
                    AND NganHang=@bank AND TaiKhoanNhan=@account;
                IF @previous IS NULL BEGIN
                    IF EXISTS(SELECT 1 FROM thanhtoanqr WHERE MaDonHang=@id AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0))
                        THROW 50001,N'Đã có QR chờ thu. Kiểm tra và hủy mã cũ trong Ca bán trước khi đổi thanh toán.',1;
                    DELETE FROM thanhtoanqr WHERE MaDonHang=@id AND TrangThai IN ('ChoThanhToan','DaHuy');
                    IF EXISTS (SELECT 1 FROM thanhtoanqr WHERE MaDonHang=@id)
                        THROW 50001,N'Đơn đã có giao dịch. Hãy kiểm tra hóa đơn.',1;
                    INSERT thanhtoanqr (CaId,TienMatGop,MaDonHang,MaThamChieuThanhToan,TongTienMon,GiamGia,TienPhaiTra,SoDienThoai,MaNhanVien,MaBan,NganHang,TaiKhoanNhan,TrangThai,NgayTao,HanThanhToan)
                    VALUES (@ca,@cash,@id,@code,@subtotal,@saving,@payable,NULLIF(@phone,N''),@employee,@table,@bank,@account,'ChoThanhToan',GETDATE(),DATEADD(minute,30,GETDATE()));
                    IF @cash>0 INSERT NhatKy(Nguoi,TacVu,ChiTiet) VALUES(@employee,N'Nhận tiền mặt chờ QR',CONCAT(@id,N' · ',@code,N' · ',@cash,N' đ'));
                END;
                COMMIT; SELECT ISNULL(@previous,@code);",
                Arg("@id", orderId), Arg("@code", "CF" + Guid.NewGuid().ToString("N").Substring(0, 20).ToUpperInvariant()),
                Arg("@subtotal", subtotal), Arg("@saving", saving), Arg("@payable", subtotal - saving - cash), Arg("@cash",cash),
                Arg("@phone", phone), Arg("@employee", employee), new SqlParameter("@table", SqlDbType.Int) { Value = table },
                Arg("@bank", QrBank), Arg("@account", string.IsNullOrWhiteSpace(QrSubAccount) ? QrAccount : QrSubAccount));
            return Convert.ToString(result.Rows[0][0]);
        }

        private bool HasPendingLineEdits()
        {
            foreach (GridViewRow row in lines.Rows)
            {
                int quantity;
                if (!int.TryParse(((TextBox)row.FindControl("lineQuantity")).Text, out quantity) ||
                    quantity != Convert.ToInt32(lines.DataKeys[row.RowIndex].Values["SoLuong"]) ||
                    ((TextBox)row.FindControl("lineNote")).Text != Convert.ToString(lines.DataKeys[row.RowIndex].Values["GhiChuMon"]))
                    return true;
            }
            return false;
        }

        private static string NewCode(string prefix)
        {
            return prefix + Guid.NewGuid().ToString("N").Substring(0, 28);
        }

        private void Run(Action action)
        {
            try
            {
                action();
            }
            catch (SqlException e) when (e.Number == 50001 || e.Number == 1205)
            {
                Show(e.Number == 1205 ? "Dữ liệu đang được cập nhật. Vui lòng thử lại." : e.Message);
            }
        }

        private void Show(string text)
        {
            preserveLineEdits = true;
            message.Text = Server.HtmlEncode(text);
            message.Visible = true;
        }
    }
}
