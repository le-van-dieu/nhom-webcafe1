# Vận hành Mộc Café

> **Thành viên nhóm tải code để thử** — Dùng [hướng dẫn chạy Debug](README.md#3-chạy-thử-bằng-visual-studio). Các bước vận hành bên dưới dành cho cấu hình quán riêng. Bản thử dùng dữ liệu mẫu và mô phỏng thanh toán tại máy.

[Quầy pha chế](docs/van-hanh/bar.png) · [Menu điện thoại](docs/van-hanh/menu.png) · [Kho](docs/van-hanh/stock.png) · [Sổ quỹ](docs/van-hanh/shift.png) · [Lợi nhuận](docs/van-hanh/profit.png)

Các ảnh minh họa dùng dữ liệu kiểm thử riêng.

## Bắt đầu trên máy tại quán

1. Mở [trang đăng nhập](http://localhost:50895/Login.aspx). Khi nâng cấp, dùng tài khoản hiện tại. Ở lần đầu, nhập lại mật khẩu cũ, sau đó nhập mật khẩu mới từ 12 ký tự hai lần. Tài khoản mẫu cần thiết lập trên máy cục bộ trước khi mở Internet. Khóa các tài khoản không sử dụng.
2. Mỗi người dùng tài khoản cá nhân. Quản lý mở [Kho & Công thức](http://localhost:50895/VanHanh.aspx?tab=stock) để khai báo nguyên liệu, đơn vị và ngưỡng cảnh báo. Mở ca trước khi nhập hàng. Dùng đơn vị nhất quán, ví dụ mua 1 kg cà phê thì nhập 1.000 g nếu định lượng theo g. Nhập **tổng tiền cả lô**, sau đó đặt định lượng cho từng món. Nhập 0 trong công thức để bỏ một nguyên liệu.
3. Thu ngân mở [Ca bán & Sổ quỹ](http://localhost:50895/VanHanh.aspx?tab=shift) và nhập tiền mặt đầu ca. Mỗi người có một ca đang mở. Ghi thu khác và chi phí hoạt động tại đây. Nhập hàng trong kho sẽ tự ghi phiếu chi nhập kho, không ghi thêm phiếu chi lần nữa.
4. Chọn bàn trên [màn hình bán hàng](http://localhost:50895/GoiMonThanhToan.aspx). Nhân viên có thể gọi món trực tiếp, hoặc khách gửi yêu cầu từ mã QR bàn. Nhập lý do khi giảm số lượng hoặc xóa món. Thu ngân, quản lý và admin có thể thu tiền. Chỉ quản lý và admin được giảm thêm.
5. Trong [Quầy pha chế](http://localhost:50895/VanHanh.aspx?tab=bar), duyệt hoặc từ chối phiếu khách gửi. Chọn **Bắt đầu** rồi **Hoàn thành**. Quầy tự tải lại khoảng 3,5 giây một lần khi tab đang hiển thị. Mỗi lần gọi thêm tạo phiếu pha chế riêng. Khi sửa món đang pha, kiểm tra ghi chú và số lượng mới.
6. Duyệt xong các phiếu đang chờ trước khi thu tiền. Chỉ bấm xác nhận tiền mặt sau khi nhận đủ. Chuyển khoản được xác nhận bằng webhook có chữ ký. Nếu quay lại phương thức tiền mặt khi còn QR, kiểm tra tiền vào và hủy QR trong ca bán trước.
7. Cuối ca kiểm tra QR còn chờ, thu chi, tiền đếm được. **Quỹ phải có** bằng tiền đầu ca cộng bán tiền mặt và thu khác bằng tiền mặt, trừ chi phí, nhập hàng và hoàn bằng tiền mặt. Chuyển khoản không làm thay đổi tiền trong ngăn kéo. Cần ghi lý do nếu có chênh lệch. Dùng **In ca** để in hoặc lưu PDF.

## Gộp bàn, tách bàn và chia hóa đơn

Trên [Gọi món & Đơn hàng](http://localhost:50895/GoiMonThanhToan.aspx), chọn bàn đang có món. Lưu các dòng vừa sửa trước khi chuyển món. Xử lý yêu cầu gọi món và QR thanh toán đang chờ trước.

- **Gộp bàn** chuyển tất cả món từ bàn hiện tại sang một bàn đang phục vụ, trả bàn nguồn về trống. Muốn chuyển nguyên bàn sang bàn trống, dùng **Chuyển bàn** trong Quản lý bàn.
- **Tách bàn** chuyển số lượng đã chọn sang bàn trống. **Chia hóa đơn** tạo một phần riêng trên cùng bàn. Cả hai thao tác đều phải để lại ít nhất một món trên đơn gốc. Món đã pha giữ trạng thái khi chuyển.
- Thu tiền từng phần theo giá và ưu đãi trên phần đó. Từ hóa đơn đã thu, chọn **Về đơn gốc**. Khi còn phần chưa thanh toán, chọn nút **Phần** trên đơn gốc để mở lại hoặc **Nhập lại đơn gốc** để gộp. Đóng bàn sau khi xử lý hết các phần riêng.

## Thu tiền mặt và QR cùng lúc

1. Chọn **Tiền mặt + QR**, nhập số tiền mặt thực nhận và đánh dấu đã nhận. Số này phải dương và nhỏ hơn tổng sau giảm giá.
2. Ví dụ tổng 39.000 đ, giảm 1.000 đ và đã nhận 10.000 đ tiền mặt thì QR chỉ thu 28.000 đ. Chờ xác nhận SePay. Hóa đơn ghi tổng 38.000 đ và tách rõ hai khoản. Chỉ phần tiền mặt cộng vào quỹ.
3. Nếu đã tạo QR, không thu lại tiền mặt. Mở **Ca bán & Sổ quỹ** để kiểm tra số đã giữ. Tiền mặt tạm giữ được liệt kê riêng, chưa cộng vào doanh thu cho đến khi nhận đủ. Khi QR hết hạn hoặc muốn hủy, đối chiếu tiền vào trước. Nếu khách chưa chuyển, trả lại tiền mặt, đánh dấu đã trả, ghi lý do và hủy mã. Khi còn khoản này, hệ thống chặn chốt ca và sửa đơn. Nếu khách đã chuyển, kiểm tra giao dịch trước khi xử lý tiếp.
4. Khi hoàn toàn bộ hóa đơn kết hợp, trả lại đúng từng phần theo phương thức ban đầu rồi ghi hoàn tiền trong Đối soát. Ứng dụng chỉ ghi nhận việc hoàn.

## Size, topping và tự ngừng bán

Giá mẫu cho đồ uống là S bằng giá gốc, M thêm 5.000 đ, L thêm 10.000 đ, trân châu thêm 5.000 đ, kem thêm 8.000 đ. Mặc định size M dùng 1,2 lần công thức S và L dùng 1,5 lần. Nhóm có chữ “Bánh” chỉ dùng giá gốc. Quản lý sửa giá, hệ số M/L, thêm hoặc ngừng bán topping tại [Kho & Công thức](http://localhost:50895/VanHanh.aspx?tab=stock).

- Nhập nguyên liệu, đặt định lượng theo size S cho từng món, liên kết mỗi topping với nguyên liệu và lượng dùng mỗi phần. Chưa cấu hình công thức thì món vẫn bán được và chưa thể tính đủ giá vốn hoặc tự ngừng theo nguyên liệu đó.
- Khi thêm món hoặc duyệt phiếu QR bàn, hệ thống giữ nguyên liệu cho đơn đang mở. Số còn dùng bằng tồn kho trừ lượng đã giữ. Nếu thiếu, hệ thống chặn thêm món hoặc tùy chọn tương ứng, kể cả khi nhiều món cùng dùng một nguyên liệu. Sau khi nhập đủ hàng, tải lại thực đơn để thấy thay đổi. Món ngừng bán thủ công vẫn giữ trạng thái đó.
- Mỗi lần gọi thêm tạo một dòng riêng, giữ giá, size, topping và định lượng đã chọn. Khi thu tiền hệ thống trừ kho một lần. Giảm hoặc xóa món trước khi thu tiền giải phóng phần nguyên liệu tương ứng. Nếu món đã pha nhưng bị hủy, kiểm kê phần hao hụt thực tế.

## Bán khi mất mạng

Dùng Chrome hoặc Edge trên máy của quán, với localhost hoặc tên miền HTTPS. Mở quầy và [Bán khi mất mạng](http://localhost:50895/BanOffline.html) một lần khi còn mạng để máy lưu thực đơn và danh sách bàn. Dùng cùng trình duyệt và cùng địa chỉ web. Nên lưu trang này vào dấu trang.

- Chọn bàn, chọn món, mở giỏ, bấm **Lưu và đồng bộ**. Chỉ các đơn đã bấm lưu mới được giữ trên trình duyệt này. Không dùng chế độ ẩn danh, xóa dữ liệu trình duyệt hay ghi thông tin nhạy cảm vào ghi chú. Các bản tạm chưa gửi không nằm trong bản sao lưu SQL.
- Khi mạng trở lại, giữ trang bán hàng hoặc trang đơn tạm đang mở. Máy kiểm tra phiên đăng nhập và tự gửi lại bằng mã duy nhất. Nếu đã đóng trang, mở lại và đăng nhập đúng nhân viên. Phiếu chưa đồng bộ chưa vào quầy pha chế, chưa trừ kho và chưa thể thanh toán. Không xác nhận QR khi mất mạng.
- Nếu bàn đã đổi lượt khách, giá thay đổi hoặc không đủ kho, đơn nằm lại trong danh sách chờ kèm lý do. Sau khi xử lý nguyên nhân, chọn **Thử lại**. Nếu cần thay bàn hoặc giá, đối chiếu đơn trên máy chủ rồi nhập lại chính xác và chọn **Bỏ bản tạm**. Kiểm tra danh sách chờ trên từng máy trước khi thu tiền hoặc chốt ca.

## Đối soát và quản lý

- [Đối soát & Hoàn tiền](http://localhost:50895/VanHanh.aspx?tab=reconcile) lưu giao dịch có mã Cafe nhận được từ webhook gồm giao dịch đã thu, quá hạn, không khớp, sai tài khoản hoặc chuyển thêm. Cùng ID không được tính lại. Quản lý ghi lý do sau khi đối chiếu ngân hàng. Ghi chú không làm hóa đơn chuyển sang đã thanh toán. Không tự yêu cầu khách chuyển lần hai.
- Nếu SePay không gửi được thông báo, xem Lịch sử gửi trên SePay và gửi lại sau khi kiểm tra. So sánh sổ quỹ với sao kê độc lập mỗi ngày. Chưa có kết nối API sao kê. Không thể phát hiện tự động giao dịch chưa từng tới webhook.
- Hoàn tiền cần quản lý có ca mở. Thực hiện trả tiền bên ngoài ứng dụng theo phương thức gốc, sau đó **Ghi hoàn tiền** toàn bộ một lần. Không xóa hóa đơn hay tự nhập lại nguyên liệu. Xem các thao tác trong [Nhật ký](http://localhost:50895/VanHanh.aspx?tab=audit).
- Sổ kho trừ theo định lượng đã giữ khi gọi món. Giá nhập được tính bình quân theo số lượng tồn. Khi tồn âm, hệ thống vẫn ghi hóa đơn đã nhận tiền và cảnh báo kiểm kê. Kiểm kê chỉnh số lượng, không ghi tiền thu chi. Chi phí hao hụt ngoài công thức cần theo dõi riêng.
- [Lợi nhuận](http://localhost:50895/VanHanh.aspx?tab=profit) so sánh tháng đã chọn với tháng trước. Lợi nhuận ước tính bằng doanh thu gốc trừ tiền hoàn trong tháng và giá vốn, cộng thu khác, trừ chi hoạt động. Không trừ tiền mua nguyên liệu hai lần. Báo cáo tổng quan và Excel bán hàng hiển thị doanh thu trước hoàn. Báo cáo này phục vụ nội bộ, chưa bao gồm các chi phí chưa nhập.

## QR gọi món tại bàn

Quản lý mở [Mã QR bàn](http://localhost:50895/VanHanh.aspx?tab=qr). Có thể thử bằng **Mở menu** ngay trên máy. Khi vận hành, mở trang này bằng tên miền HTTPS cố định, in lại mã rồi quét thử từ điện thoại. QR sinh tại máy, mã từng bàn có thể thay đổi. Khi đổi mã, bản in cũ mất hiệu lực. Bàn phải có đơn đang phục vụ mới gửi được món. Đây là mã xem menu, khác mã chuyển khoản chỉ dùng cho một hóa đơn. Đường hầm tạm chỉ nhận webhook, không cung cấp truy cập menu.

## Cài và cập nhật

- Với cài mới để thử, chạy quanlyquancafe.sql trên SQL Server trống. Với hệ thống đang có dữ liệu, sao lưu, chạy migrations/20261219_sepay_qr.sql nếu chưa có bảng QR. Không chạy lại script tạo mẫu trên dữ liệu quán.
- Dùng SQL Server 2017 trở lên, mức tương thích từ 140. Xử lý hết phiếu bàn và QR chờ, tạm ngừng thao tác khi nâng cấp. Chạy tools/Upgrade-Cafe.ps1 bằng PowerShell 7 trong thư mục gốc. Mặc định dùng SQL Server Express `.\SQLEXPRESS`, database quanlyquancafe. Truyền tham số -Connection khi dùng SQL Server khác. Công cụ áp dụng 20261219_operations.sql rồi 20261219_sales.sql, tạo bảng, view, trigger, thủ tục bán hàng và chuyển mật khẩu cũ. Khi đã có DongId, công cụ bỏ qua migration vận hành cũ. Không chạy riêng migration vận hành cũ trên bản mới. Chạy lại không xóa nghiệp vụ. Không khôi phục migration mật khẩu rõ cũ.
- Build bằng Visual Studio hoặc MSBuild với workload ASP.NET và target .NET Framework 4.7.2. Vị trí cấu hình nằm trong N9_QLCAFE/N9_QLCAFE/Web.config. Khóa HMAC riêng của Cafe trên máy này nằm ngoài mã nguồn trong thư mục E:\CV Ung Dung\MocCafe. Không chia sẻ file khóa và mã bàn công khai.
- Khi chuyển sang hosting Windows/IIS, xuất bản **Release**, thay CONFIGURE_SQL_SERVER bằng máy SQL Server thực, dùng kết nối có mã hóa và quyền tối thiểu. Máy chủ ứng dụng và SQL cùng dùng giờ Việt Nam. Thiết lập HTTPS bắt buộc ở IIS, cấp quyền ghi giới hạn cho Hinhanh, Content/avatars và App_Data. Lưu khóa ngoài web root, mặc định bản Release dùng %ProgramData%\MocCafe\sepay-hmac.txt. Chỉ cấp quyền đọc cho tài khoản ứng dụng. Không mở Internet trước khi thay mật khẩu mẫu, loại bỏ dữ liệu minh họa và xác minh quyền.
- Dùng webhook Cafe riêng trỏ tới /SePayWebhook.ashx của tên miền cố định, lọc đúng tài khoản BIDV và VA của quán. Kiểm tra gửi thử và đối chiếu một giao dịch thực được chủ quán cho phép trước khi chạy chính thức. Không dùng đường dẫn tạm cho vận hành dài hạn.

## Sao lưu và phục hồi

Tác vụ Windows **MocCafe-SQLExpress-Daily** chạy lúc 22:30 với tài khoản Windows của quán. Cần máy đang bật, tài khoản đăng nhập và dịch vụ SQL Server Express (`MSSQL$SQLEXPRESS`) đang chạy. Khi đổi máy hoặc vị trí dự án, chạy lại tools/Install-CafeBackup.ps1. Công cụ cấp quyền giới hạn cho dịch vụ SQL Server trên thư mục `Backups\SqlStaging`, để SQL Server ghi `.bak` tạm rồi sao chép bản đã kiểm tra vào E:\CV Ung Dung\MocCafe\Backups. Bản sao gồm .bak có checksum, .zip chứa ảnh và phiếu sự cố, .ok đánh dấu hoàn tất. Giữ ít nhất 30 bản thành công. Nếu thiếu .ok, kiểm tra backup-errors.log và kết quả Task Scheduler. File khóa cần lưu riêng ở nơi an toàn.

Khi cần phục hồi, dừng thu tiền, sao lưu hiện trạng và phục hồi .bak vào **database mới**, đối chiếu đơn, ca và giao dịch trước khi đổi kết nối. Khôi phục ảnh từ .zip đúng thư mục. Khi lên hosting phải cấu hình lịch sao lưu của máy chủ và một bản lưu ngoài máy. Không cấp quyền quản trị SQL cho tài khoản web chỉ để sử dụng nút sao lưu.
