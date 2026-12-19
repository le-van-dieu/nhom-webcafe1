# N9_QLCAFE - HỆ THỐNG QUẢN LÝ CỬA HÀNG CAFÉ (NHÓM 9)

> **Chạy thử ngay** — Giải nén → mở **N9_QLCAFE.sln** → **Debug / IIS Express** → **F5** → đăng nhập `admin` / `admin`. Cần SQL Server Express. [Xem hướng dẫn và tài khoản](#3-chạy-thử-bằng-visual-studio).

> **Dự án môn học:** Lập trình Web / Ứng dụng Web  
> **Nền tảng:** ASP.NET Web Forms (.NET Framework 4.7.2), Bootstrap 5, SQL Server
> **Tông màu chủ đạo:** Xanh dương & Trắng (Blue & White Modern UI)

---

## 1. THÀNH VIÊN NHÓM 9 & PHÂN CHIA ĐẶC TẢ

Theo tài liệu đặc tả **Nhóm 9.docx** (Mục 5):

| Thành viên | Phân hệ phụ trách | Mã chức năng đặc tả | Trang giao diện tương ứng |
|---|---|---|---|
| **Nguyễn Anh Kỳ** | Quản lý đồ uống & danh mục | `F06` → `F13` | [DoUong.aspx](N9_QLCAFE/N9_QLCAFE/DoUong.aspx) |
| **Lư Quốc Thắng** | Quản lý bàn, khu vực & đặt bàn | `F14` → `F26` | [BanVaDatBan.aspx](N9_QLCAFE/N9_QLCAFE/BanVaDatBan.aspx) |
| **Lê Văn Điều** | Gọi món (POS), đơn hàng & thanh toán | `F27` → `F44` | [GoiMonThanhToan.aspx](N9_QLCAFE/N9_QLCAFE/GoiMonThanhToan.aspx) |
| **Nguyễn Nhật Anh** | Tài khoản, phân quyền, nhân viên & thống kê | `F01` → `F05`, `F45` → `F58` | [NhanVienTaiKhoan.aspx](N9_QLCAFE/N9_QLCAFE/NhanVienTaiKhoan.aspx), [Default.aspx](N9_QLCAFE/N9_QLCAFE/Default.aspx) |
| **Mẫn Vinh** | Kiểm thử, nghiệm thu quy tắc & báo lỗi | `NF01` → `NF08`, Test Cases | [KiemThuNghiemThu.aspx](N9_QLCAFE/N9_QLCAFE/KiemThuNghiemThu.aspx), [Login.aspx](N9_QLCAFE/N9_QLCAFE/Login.aspx) |

---

## 2. DANH MỤC CÁC TRANG GIAO DIỆN (UI)

1. **Khung giao diện chung:**
   - `Site.Master`: Sidebar điều hướng, Topbar tìm kiếm nhanh, menu người dùng, Modal đổi mật khẩu (`F03`).
   - `Content/site.css`: Tùy biến toàn bộ màu sắc chủ đạo xanh dương - trắng, kiểu dáng thẻ KPI, bàn café, menu món nước.
2. **Thống kê Doanh thu:** `Default.aspx`
   - Bộ lọc thời gian theo ngày, tháng, năm (`F51`, `F52`, `F53`, `F56`).
   - 4 thẻ KPI doanh thu, số lượng đơn thanh toán (`F54`), số ly bán được.
   - Biểu đồ doanh thu 7 ngày (`F57`), tỷ lệ tiền mặt/chuyển khoản (`F39`, `F40`).
   - Bảng Top 5 món bán chạy nhất (`F55`) và phân chia công việc 5 thành viên.
3. **Quản lý Đồ uống & Menu:** `DoUong.aspx`
   - Chế độ xem dạng bảng chi tiết và dạng lưới Menu trực quan cho nhân viên (`F13`).
   - Modal Thêm / Sửa đồ uống, hình ảnh, mô tả, cập nhật giá (`F06`, `F07`, `F11`).
   - Modal Quản lý danh mục sản phẩm (`F10`).
   - Cảnh báo quy tắc: món ngừng kinh doanh (`F08`), hết hàng (`F12`).
4. **Quản lý Bàn & Đặt bàn trước:** `BanVaDatBan.aspx`
   - Sơ đồ bàn trực quan theo khu vực tầng 1, tầng 2, sân vườn (`F17`).
   - Trạng thái bàn: Trống, Đang sử dụng, Đã đặt trước (`F18`).
   - Modal Thêm/Sửa bàn (`F14`, `F15`), Chuyển bàn (`F19`), Khu vực (`F17`).
   - Tab Quản lý & Lịch đặt bàn trước (`F21`, `F22`, `F24`, `F25`, `F26`), trạng thái No-show / hủy (`F23`).
5. **Gọi món (POS) & Thanh toán Hóa đơn:** `GoiMonThanhToan.aspx`
   - Quầy POS 2 cột với menu có ảnh và đơn của bàn đang chọn. Chạm món để thêm một ly, tìm món theo tên hoặc danh mục (`F28`, `F29`).
   - Chỉnh số lượng (`F30`), xóa món (`F31`), ghi chú món ít đá/ít đường (`F32`), tạm tính (`F33`), giảm giá (`F38`).
   - Chọn phương thức Tiền mặt (`F39`) hoặc Chuyển khoản (`F40`). Màn hình kiểm tra thanh toán hiển thị tiền món, giảm giá thành viên, giảm thêm và số tiền cần thu.
   - Tra cứu lịch sử hóa đơn theo mã hoặc ngày (`F43`, `F44`).
   - Xác nhận đã nhận tiền để lưu hóa đơn, trả bàn về trống và mở hóa đơn để in (`F36`, `F41`, `F42`).
6. **Nhân viên & Tài khoản Phân quyền:** `NhanVienTaiKhoan.aspx`
   - Danh sách hồ sơ nhân viên (`F45`, `F46`, `F47`, `F48`).
   - Quản lý chức vụ làm việc (`F49`), liên kết tài khoản (`F50`).
   - Tab Quản lý tài khoản hệ thống (`F05`) kèm Ma trận phân quyền Admin / Quản lý / Nhân viên (`F04`, `NF03`).
7. **Quản lý Khách hàng & Thành viên:** `KhachHang.aspx`
   - Danh sách khách hàng thân thiết, khách VIP, tích điểm và ưu đãi giảm giá (`F38`).
8. **Kiểm thử, Nghiệm thu & Báo lỗi:** `KiemThuNghiemThu.aspx`
   - Bảng đánh giá nghiệm thu 8 yêu cầu phi chức năng (`NF01` - `NF08`).
   - Kịch bản test quy tắc nghiệp vụ (ràng buộc không xóa vật lý món đã bán, kiểm tra trùng bàn, tính tiền chính xác).
   - Modal Sao lưu & Phục hồi cơ sở dữ liệu MySQL (`NF07`).
   - Modal Ghi nhận lỗi / Bug mới cho Tester.
9. **Trang Đăng nhập:** `Login.aspx`
   - Giao diện đăng nhập hệ thống (`F01`) kèm chọn vai trò truy cập và thông tin nhóm.

---

## 3. Chạy thử bằng Visual Studio

1. Tải nhánh `main`, giải nén toàn bộ hoặc dùng `git clone`. Mở **N9_QLCAFE.sln** ở thư mục gốc. Nếu Visual Studio yêu cầu chọn dự án khởi động, chọn **N9_QLCAFE**.
2. Chọn **Debug**, **IIS Express**, nhấn **F5** hoặc **Ctrl+F5**. Có thể chạy **ChayThu.cmd** thay cho việc mở Visual Studio. Nếu máy hỏi chứng chỉ phát triển khi truy cập HTTPS, dùng ChayThu.cmd để thử qua HTTP localhost.
3. Chờ trang đăng nhập. Lần đầu ứng dụng tự tạo `MocCafe_Nhom9_Demo` trong `.\SQLEXPRESS`, tạo các bảng, nạp món, bàn, công thức và kho mẫu. Không cần SSMS, sửa Web.config hoặc chạy SQL thủ công. Các lần sau dữ liệu thử được giữ lại trên máy đó.

| Tài khoản | Mật khẩu thử | Vai trò |
|---|---|---|
| `admin` | `admin` | Quản trị |
| `thungan01` | `Test@12345` | Thu ngân |
| `phache01` | `Test@12345` | Nhân viên |

**Yêu cầu trên Windows** — Trong Visual Studio Installer → Modify, kiểm tra **ASP.NET and web development**, **IIS Express**, **.NET Framework 4.7.2 targeting pack / SDK** và **SQL Server Express** 2017 trở lên. Nếu báo thiếu MSB3644, cài targeting pack 4.7.2. Nếu báo chưa mở được dữ liệu, kiểm tra SQL Server Express và chạy lại. SSMS chỉ là công cụ quản trị, còn SQL Server Express phải đang chạy dịch vụ `MSSQL$SQLEXPRESS`. Khi có lỗi đường dẫn, thử giải nén vào thư mục ngắn như `C:\Code\Cafe`.

### Thử các chức năng

- Đăng nhập admin, mở **Ca bán & Sổ quỹ** và nhập tiền đầu ca. Sang **Gọi món & Đơn hàng**, chọn Bàn 02 đã có món. Chọn đồ uống, size và topping. Thử **Chia hóa đơn** hoặc **Tách bàn** theo số lượng. Có thể gộp hai bàn có đơn đang mở.
- Chọn **Tiền mặt + QR**, nhập phần đã nhận, đánh dấu xác nhận rồi bấm **Thanh toán**. Dùng **Mô phỏng nhận tiền QR** để xem hóa đơn và kiểm tra số tiền từng phương thức trong ca. Đây là QR mẫu, không có kết nối tài khoản ngân hàng. Chế độ mô phỏng chỉ được biên dịch cho Debug và giới hạn ở localhost trên dữ liệu thử.
- Trong **Mã QR bàn**, chọn **Mở menu** trên bàn đang phục vụ. Gửi phiếu rồi vào **Quầy pha chế** để duyệt. Menu bản thử chỉ mở trên cùng máy.
- Kho mẫu có 3 bánh Tiramisu. Thêm đủ 3 bánh vào đơn, kiểm tra món hết hàng, giảm số lượng hoặc nhập kho để mở bán lại.
- Mở **Bán khi mất mạng** một lần khi còn kết nối. Dùng chế độ Offline trong DevTools của Chrome hoặc Edge để lưu đơn. Bật lại mạng, giữ trang mở để kiểm tra đồng bộ. Dùng đúng trình duyệt, địa chỉ, cổng và tài khoản cũ.

### Dữ liệu thật

Không triển khai cấu hình thử lên Internet. Bản Release bỏ mã khởi tạo dữ liệu và chức năng mô phỏng. Với cơ sở dữ liệu riêng, xem [hướng dẫn vận hành](VAN_HANH.md). Tắt `CafeLocalDemo`, cấu hình kết nối SQL và khai báo các giá trị `CafeQrBank`, `CafeQrAccount`, `CafeQrSubAccount`, `CafeQrAccountHolder`, `SePayWebhookSecretFile` trong cấu hình riêng của máy chủ. Không commit thông tin nhận tiền, bản sao dữ liệu hoặc khóa ký. Nếu dùng `Cafe.local.config` riêng thì file này có phần tử gốc `appSettings` và cần được cấu hình riêng trên từng máy. Webhook thật kiểm tra chữ ký và đối chiếu số tiền trước khi thu.

---

## 4. QUY TRÌNH LÀM VIỆC NHÓM VỚI GIT & GITHUB (TRÁNH XUNG ĐỘT / CONFLICT)

Để cả 5 thành viên cùng làm việc trơn tru, **không bị ghi đè mất code hoặc bị lỗi trùng lặp (Conflict)**, tất cả thành viên trong nhóm cần tuân thủ quy trình dưới đây:

### 4.1. Lần đầu tiên lấy code về máy (Clone)
Mở Terminal / PowerShell / Git Bash tại thư mục muốn lưu dự án:
```bash
git clone https://github.com/le-van-dieu/nhom-webcafe1.git
cd nhom-webcafe1
```
Sau đó mở file `N9_QLCAFE/N9_QLCAFE.sln` trên Visual Studio và làm việc bình thường.

---

### 4.2. Nguyên tắc vàng để KHÔNG BAO GIỜ bị xung đột code
1. **Mỗi người một nhánh (Branch) riêng**: Tuyệt đối **không code trực tiếp trên nhánh `main`**.
2. **Ai làm file người nấy**: Mỗi thành viên chỉ sửa các file `.aspx` và `.cs` thuộc phân hệ của mình đã phân công ở Mục 1 (Ví dụ: Anh Kỳ làm `DoUong.aspx`, Thắng làm `BanVaDatBan.aspx`, Điều làm `GoiMonThanhToan.aspx`...).
3. **Trước khi bắt đầu code**: Luôn cập nhật code mới nhất từ GitHub về máy (`git pull`).
4. **Không commit file rác / file biên dịch**: Thư mục `.vs/`, `bin/`, `obj/` đã được chặn trong `.gitignore`. Không dùng lệnh ép thêm (`git add -f`) các thư mục này.

---

### 4.3. Quy trình làm việc hàng ngày (3 giai đoạn)

#### 🔹 Giai đoạn 1: Bắt đầu làm việc (Tạo hoặc chuyển sang nhánh của mình)
Đặt tên nhánh theo tên bạn hoặc tính năng bạn làm:
- Nguyễn Anh Kỳ: `feat/douong`
- Lư Quốc Thắng: `feat/ban-datban`
- Lê Văn Điều: `feat/pos-thanhtoan`
- Nguyễn Nhật Anh: `feat/nhanvien-thongke`
- Mẫn Vinh: `feat/kiemthu-nghiemthu`

Lệnh tạo nhánh mới (chỉ làm lần đầu):
```bash
git checkout main
git pull origin main
git checkout -b feat/douong
```
*(Từ các lần sau chỉ cần chuyển vào nhánh của mình: `git checkout feat/douong`)*

---

#### 🔹 Giai đoạn 2: Lưu và đẩy code của mình lên GitHub
Sau khi code và kiểm tra chạy thử trên Visual Studio thành công:
```bash
# 1. Xem các file mình vừa chỉnh sửa
git status

# 2. Thêm các file thay đổi vào danh sách chuẩn bị lưu
git add .

# 3. Lưu commit kèm thông điệp rõ ràng
git commit -m "Mo ta ngan gon cong viec vua lam (VD: Hoan thien xu ly them do uong F06)"

# 4. Đẩy nhánh của mình lên GitHub (chỉ đẩy nhánh của mình, KHÔNG đẩy đè main)
git push origin feat/douong
```

---

#### 🔹 Giai đoạn 3: Đồng bộ code mới nhất của các bạn khác về máy mình
Khi một bạn khác đã đẩy code mới lên `main`, để lấy về nhánh mình mà không bị lỗi:
```bash
# 1. Chuyển về nhánh main và kéo code mới nhất về
git checkout main
git pull origin main

# 2. Chuyển lại về nhánh của mình
git checkout feat/douong

# 3. Gộp code mới từ main vào nhánh của mình
git merge main

# 4. Kiểm tra lại web trên Visual Studio, nếu ổn thì đẩy nhánh mình lên lại
git push origin feat/douong
```

---

### 4.4. Cách xử lý khi gặp Xung Đột (Merge Conflict)

Nếu vô tình 2 bạn cùng sửa vào cùng 1 dòng trong file chung (ví dụ `Web.config` hoặc `Site.Master`):
1. Git sẽ báo thông báo `CONFLICT (content): Merge conflict in ...`.
2. Mở file bị báo đỏ lên trong Visual Studio (hoặc VS Code).
3. Bạn sẽ thấy dấu hiệu:
   ```text
   <<<<<<< HEAD (Code hiện tại trên máy bạn)
   Code của bạn
   =======
   Code của bạn khác trên GitHub
   >>>>>>> main
   ```
4. **Cách giải quyết:** Thảo luận với bạn trong nhóm để chọn giữ đoạn nào (hoặc kết hợp cả 2), sau đó xóa các ký hiệu `<<<<<<<`, `=======`, `>>>>>>>` đi và lưu file lại.
5. Chạy lệnh hoàn tất:
   ```bash
   git add .
   git commit -m "Giai quyet conflict merge tu main"
   git push origin <ten-nhanh-cua-ban>
   ```

---

### 4.5. Lệnh hữu ích khi muốn cất tạm code chưa làm xong (`git stash`)
Nếu bạn đang code dở mà cần kéo code mới về ngay:
```bash
git stash             # Cất tạm code dở vào ngăn kéo bí mật
git pull origin main  # Kéo code mới về
git stash pop         # Lấy lại code đang làm dở ra làm tiếp
```
