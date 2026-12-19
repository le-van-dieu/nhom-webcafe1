-- Mộc Café. SQL Server 2017+, database compatibility >= 140.
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
BEGIN TRAN;
IF OBJECT_ID('dbo.CaBan') IS NULL THROW 50001,N'Chưa nâng cấp vận hành.',1;
IF COL_LENGTH('dbo.chitietdonhang','DongId') IS NULL
BEGIN
 IF EXISTS (SELECT 1 FROM GoiTuBan WHERE TrangThai=0)
    THROW 50001,N'Cần xử lý hết phiếu gọi món tại bàn trước khi nâng cấp.',1;
 IF EXISTS (SELECT 1 FROM thanhtoanqr WHERE TrangThai='ChoThanhToan' AND HanThanhToan>GETDATE())
    THROW 50001,N'Chờ xử lý hết giao dịch QR trước khi nâng cấp.',1;
 CREATE TABLE dbo.CafeSize(Co varchar(1) PRIMARY KEY,PhuThu int NOT NULL CHECK(PhuThu>=0),HeSo decimal(5,2) NOT NULL CHECK(HeSo>0));
 INSERT CafeSize VALUES('S',0,1),('M',5000,1.2),('L',10000,1.5);
 CREATE TABLE dbo.CafeTopping(Id int IDENTITY PRIMARY KEY,Ten nvarchar(50) NOT NULL UNIQUE,Gia int NOT NULL CHECK(Gia>=0),
    NL int NULL REFERENCES NguyenLieu(Id),Luong decimal(16,3) NOT NULL DEFAULT 0, Bat bit NOT NULL DEFAULT 1);
 INSERT CafeTopping(Ten,Gia) VALUES(N'Trân châu',5000),(N'Kem',8000);
 CREATE TABLE dbo.CafeSync(Id uniqueidentifier PRIMARY KEY, Don varchar(30) NOT NULL, NV varchar(20) NOT NULL, Luc datetime2 NOT NULL DEFAULT GETDATE());
 ALTER TABLE donhang ADD DonGoc varchar(30) NULL REFERENCES donhang(MaDonHang);
 ALTER TABLE hoadon ADD TienMatGop decimal(18,2) NOT NULL DEFAULT 0 WITH VALUES;
 ALTER TABLE thanhtoanqr ADD TienMatGop decimal(18,2) NOT NULL DEFAULT 0 WITH VALUES;
 ALTER TABLE GoiTuBan ADD GioHang nvarchar(max) NULL;
 DECLARE @sql nvarchar(max)=N'';
 SELECT @sql=@sql+N'ALTER TABLE dbo.'+QUOTENAME(OBJECT_NAME(parent_object_id))+N' DROP CONSTRAINT '+QUOTENAME(name)+N';'
 FROM sys.key_constraints WHERE (parent_object_id IN (OBJECT_ID('dbo.chitietdonhang'),OBJECT_ID('dbo.MonTuBan')) AND type='PK')
 OR (parent_object_id=OBJECT_ID('dbo.PhaChe') AND type='UQ');
 EXEC sp_executesql @sql;
 ALTER TABLE chitietdonhang ADD DongId int IDENTITY PRIMARY KEY, TuyChon nvarchar(500) NOT NULL DEFAULT N'', DinhLuong nvarchar(max) NULL, ThieuGia bit NOT NULL DEFAULT 0;
 ALTER TABLE MonTuBan ADD Id int IDENTITY PRIMARY KEY;
 ALTER TABLE MonTuBan ALTER COLUMN Ten nvarchar(640) NOT NULL;
 ALTER TABLE PhaChe ADD DongId int NULL, TuyChon nvarchar(500) NOT NULL DEFAULT N'';
 EXEC(N'UPDATE p SET DongId=c.DongId FROM PhaChe p JOIN chitietdonhang c ON c.MaDonHang=p.Don AND c.MaDoUong=p.Mon;');
 CREATE INDEX IX_Don_Dong ON chitietdonhang(MaDonHang,MaDoUong);
 CREATE INDEX IX_Phieu_QR ON MonTuBan(Phieu);
 EXEC(N'CREATE UNIQUE INDEX UX_PhaChe_Dong ON PhaChe(DongId) WHERE DongId IS NOT NULL;');
 EXEC(N'CREATE INDEX IX_DonGoc ON donhang(DonGoc,TrangThaiDon);');
END;
GO
CREATE OR ALTER VIEW dbo.CafeLuong AS
 SELECT c.DongId,c.MaDonHang,c.MaDoUong,c.SoLuong,r.NL,r.Luong FROM chitietdonhang c
 CROSS APPLY OPENJSON(c.DinhLuong) WITH(NL int,Luong decimal(16,3)) r
 UNION ALL
 SELECT c.DongId,c.MaDonHang,c.MaDoUong,c.SoLuong,r.NL,r.Luong FROM chitietdonhang c
 JOIN CongThuc r ON r.Mon=c.MaDoUong WHERE c.DinhLuong IS NULL;
GO
CREATE OR ALTER VIEW dbo.CafeTon AS
 SELECT n.Id,n.Ten,n.DonVi,n.Ton,n.Gia,ISNULL(x.Giu,0) Giu,n.Ton-ISNULL(x.Giu,0) Con
 FROM NguyenLieu n OUTER APPLY(SELECT CAST(SUM(l.SoLuong*l.Luong) AS decimal(24,3)) Giu FROM CafeLuong l
 JOIN donhang d ON d.MaDonHang=l.MaDonHang WHERE d.TrangThaiDon='DangPhucVu' AND l.NL=n.Id) x;
GO
CREATE OR ALTER VIEW dbo.CafeMenu AS
 SELECT d.MaDoUong,d.TenDoUong,d.GiaBanHienTai,d.HinhAnh,k.TenDanhMuc,
 CAST(CASE WHEN k.TenDanhMuc LIKE N'%Bánh%' THEN 0 ELSE 1 END AS bit) CoSize,
 CAST(CASE WHEN EXISTS(SELECT 1 FROM CongThuc r JOIN CafeTon n ON r.NL=n.Id WHERE r.Mon=d.MaDoUong AND r.Luong>n.Con)
    THEN 0 ELSE 1 END AS bit) ConHang
 FROM douong d JOIN danhmuc k ON d.MaDanhMuc=k.MaDanhMuc WHERE d.TrangThaiKinhDoanh='ConHang';
GO
CREATE OR ALTER VIEW dbo.TongCa AS
 SELECT c.*,n.HoTen,ISNULL(h.SoDon,0) SoDon,ISNULL(h.TienMat,0) TienMat,ISNULL(h.QR,0) QR,
 ISNULL(q.Thu,0) Thu, ISNULL(q.Chi,0) Chi, ISNULL(q.Hoan,0) Hoan,
 c.Dau+ISNULL(h.TienMat,0)+ISNULL(q.BienDong,0) PhaiCo
 FROM CaBan c JOIN nhanvien n ON c.NV=n.MaNhanVien
 OUTER APPLY(SELECT COUNT(*) SoDon,SUM(CASE WHEN PhuongThucThanhToan='TienMat' THEN TienPhaiTra ELSE TienMatGop END) TienMat,
 SUM(CASE WHEN PhuongThucThanhToan<>'TienMat' THEN TienPhaiTra-TienMatGop ELSE 0 END) QR FROM hoadon WHERE CaId=c.Id) h
 OUTER APPLY(SELECT SUM(CASE WHEN s.Loai='Thu' THEN SoTien ELSE 0 END) Thu,
 SUM(CASE WHEN s.Loai IN ('Chi','NhapKho') THEN SoTien ELSE 0 END) Chi,
 SUM(CASE WHEN s.Loai='Hoan' THEN SoTien ELSE 0 END) Hoan,
 SUM(CASE WHEN s.Loai='Hoan' AND b.PhuongThucThanhToan='KetHop' THEN -b.TienMatGop
 WHEN s.PhuongThuc<>'TienMat' THEN 0 WHEN s.Loai='Thu' THEN SoTien ELSE -SoTien END) BienDong
 FROM SoQuy s LEFT JOIN hoadon b ON s.HoaDon=b.MaHoaDon WHERE s.CaId=c.Id) q;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_HoaDon ON dbo.hoadon AFTER INSERT AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN CaBan c WITH(UPDLOCK,HOLDLOCK) ON i.CaId=c.Id
     WHERE c.Id IS NULL OR c.Dong IS NOT NULL OR c.NV<>i.MaNhanVienThuNgan)
    THROW 50001,N'Hãy mở ca bán hàng trước khi thu tiền.',1;
 IF EXISTS(SELECT 1 FROM inserted i JOIN donhang d WITH(UPDLOCK,HOLDLOCK) ON d.DonGoc=i.MaDonHang WHERE d.TrangThaiDon='DangPhucVu')
    THROW 50001,N'Hãy xử lý các phần hóa đơn đã tách trước khi đóng bàn.',1;
 IF EXISTS(SELECT 1 FROM inserted WHERE (PhuongThucThanhToan='KetHop' AND (TienMatGop<=0 OR TienMatGop>=TienPhaiTra))
     OR (PhuongThucThanhToan<>'KetHop' AND TienMatGop<>0)) THROW 50001,N'Số tiền kết hợp không hợp lệ.',1;
 DECLARE @use TABLE(HD varchar(30), NL int, Luong decimal(18,3), Gia decimal(18,4), PRIMARY KEY(HD,NL));
 INSERT @use SELECT i.MaHoaDon,r.NL,SUM(r.SoLuong*r.Luong),n.Gia FROM inserted i
 JOIN CafeLuong r ON r.MaDonHang=i.MaDonHang JOIN NguyenLieu n WITH(UPDLOCK,HOLDLOCK) ON r.NL=n.Id GROUP BY i.MaHoaDon,r.NL,n.Gia;
 UPDATE n SET Ton=Ton-a.Qty FROM NguyenLieu n JOIN (SELECT NL,SUM(Luong) Qty FROM @use GROUP BY NL) a ON n.Id=a.NL;
 INSERT SoKho(NL,Luong,Gia,Sau,Loai,Nguoi,HoaDon)
 SELECT a.NL,-a.Luong,a.Gia,n.Ton,'Ban',i.MaNhanVienThuNgan,a.HD FROM @use a
 JOIN NguyenLieu n ON n.Id=a.NL JOIN inserted i ON i.MaHoaDon=a.HD;
 UPDATE h SET GiaVon=ISNULL((SELECT SUM(Luong*Gia) FROM @use u WHERE u.HD=h.MaHoaDon),0),
 ThieuCongThuc=CASE WHEN EXISTS(SELECT 1 FROM chitietdonhang d WHERE d.MaDonHang=h.MaDonHang AND
   (d.ThieuGia=1 OR NOT EXISTS(SELECT 1 FROM CafeLuong r WHERE r.DongId=d.DongId) OR EXISTS
    (SELECT 1 FROM CafeLuong r JOIN NguyenLieu n ON n.Id=r.NL WHERE r.DongId=d.DongId AND n.Gia=0))) THEN 1 ELSE 0 END
 FROM hoadon h JOIN inserted i ON h.MaHoaDon=i.MaHoaDon;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet) SELECT MaNhanVienThuNgan,N'Thu tiền',CONCAT(MaHoaDon,' · ',PhuongThucThanhToan,' · ',TienPhaiTra,N' đ · Giảm ',GiamGia,N' · Mặt kết hợp ',TienMatGop) FROM inserted;
END;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_PhaChe ON dbo.chitietdonhang AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 IF NOT EXISTS(SELECT 1 FROM inserted) AND NOT EXISTS(SELECT 1 FROM deleted) RETURN;
 IF EXISTS(SELECT 1 FROM (SELECT MaDonHang FROM inserted UNION SELECT MaDonHang FROM deleted) a
   JOIN hoadon h ON h.MaDonHang=a.MaDonHang)
    THROW 50001,N'Không thể sửa món đã xuất hóa đơn.',1;
 IF EXISTS(SELECT 1 FROM (SELECT MaDonHang FROM inserted UNION SELECT MaDonHang FROM deleted) a
    JOIN thanhtoanqr q ON q.MaDonHang=a.MaDonHang WHERE q.TrangThai='ChoThanhToan' AND (q.HanThanhToan>GETDATE() OR q.TienMatGop>0))
    THROW 50001,N'Đang có QR chờ tiền. Kiểm tra và hủy QR trong ca trước khi sửa món.',1;
 IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN deleted d ON d.DongId=i.DongId WHERE i.SoLuong>ISNULL(d.SoLuong,0))

 BEGIN
    IF EXISTS(SELECT 1 FROM inserted i JOIN deleted d ON d.DongId=i.DongId JOIN douong u ON u.MaDoUong=i.MaDoUong
       WHERE i.SoLuong>d.SoLuong AND u.TrangThaiKinhDoanh<>'ConHang') THROW 50001,N'Món đã ngừng bán.',1;
    DECLARE @lock int;
    SELECT @lock=Id FROM NguyenLieu WITH(UPDLOCK,HOLDLOCK) WHERE Id IN
      (SELECT l.NL FROM CafeLuong l JOIN inserted i ON i.DongId=l.DongId);
    IF EXISTS(SELECT 1 FROM CafeTon n JOIN CafeLuong l ON l.NL=n.Id JOIN inserted i ON i.DongId=l.DongId WHERE n.Con<0)
       THROW 50001,N'Không đủ nguyên liệu cho số lượng đã chọn. Hãy tải lại thực đơn.',1;
 END;
 UPDATE p SET SoLuong=ISNULL(i.SoLuong,0),GhiChu=LTRIM(RTRIM(COALESCE(i.GhiChuMon,N''))),CapNhat=GETDATE(),
   DaPha=CASE WHEN ISNULL(i.SoLuong,0)<p.DaPha THEN ISNULL(i.SoLuong,0) ELSE p.DaPha END,
   Nguoi=CASE WHEN p.TrangThai=2 AND i.SoLuong>p.DaPha THEN NULL ELSE p.Nguoi END,
   TrangThai=CASE WHEN i.MaDonHang IS NULL THEN 3 WHEN i.SoLuong<=p.DaPha THEN 2 WHEN p.TrangThai=1 THEN 1 ELSE 0 END
 FROM PhaChe p JOIN deleted x ON x.DongId=p.DongId LEFT JOIN inserted i ON i.DongId=x.DongId;
 INSERT PhaChe(Don,Mon,DongId,TuyChon,SoLuong,GhiChu)
 SELECT MaDonHang,MaDoUong,DongId,TuyChon,SoLuong,GhiChuMon FROM inserted i WHERE NOT EXISTS(SELECT 1 FROM PhaChe WHERE DongId=i.DongId);
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Chỉnh món',
 CONCAT(COALESCE(i.MaDonHang,d.MaDonHang),' · ',COALESCE(i.MaDoUong,d.MaDoUong),' · ',ISNULL(d.SoLuong,0),N' → ',ISNULL(i.SoLuong,0),
 N' · ',COALESCE(i.TuyChon,d.TuyChon),N' ',ISNULL(i.GhiChuMon,N''),N' ',CONVERT(nvarchar(250),SESSION_CONTEXT(N'reason')))
 FROM inserted i FULL JOIN deleted d ON d.DongId=i.DongId;
END;
GO
IF COL_LENGTH('dbo.banan','PhienBan') IS NULL ALTER TABLE banan ADD PhienBan rowversion;
GO
CREATE OR ALTER PROCEDURE dbo.CafeCart
 @cart nvarchar(max),@don varchar(30),@ban int,@token uniqueidentifier,@req uniqueidentifier,@nv varchar(20),@note nvarchar(200),
 @phieu int=NULL,@version varchar(20)=NULL
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRAN;
 DECLARE @guest bit=IIF(@token IS NULL,0,1),@status varchar(30),@rev varchar(20),@id int;
 IF @guest=0 AND @phieu IS NULL AND EXISTS(SELECT 1 FROM CafeSync WITH(UPDLOCK,HOLDLOCK) WHERE Id=@req AND NV=@nv)
 BEGIN COMMIT; SELECT Don FROM CafeSync WHERE Id=@req AND NV=@nv; RETURN; END;
 IF @guest=1
 BEGIN
   SELECT @ban=Ban FROM QrBan WITH(HOLDLOCK) WHERE Token=@token;
   IF @@ROWCOUNT<>1 THROW 50001,N'Mã bàn đã thay đổi.',1;
   IF EXISTS(SELECT 1 FROM GoiTuBan WITH(UPDLOCK,HOLDLOCK) WHERE RequestId=@req)
   BEGIN COMMIT; SELECT @don; RETURN; END;
 END;
 IF @phieu IS NOT NULL
 BEGIN
    SELECT @don=Don,@ban=Ban,@cart=GioHang,@note=GhiChu FROM GoiTuBan WHERE Id=@phieu AND TrangThai=0;
    IF @@ROWCOUNT<>1 OR @cart IS NULL THROW 50001,N'Phiếu đã xử lý hoặc thuộc phiên cũ. Kiểm tra lại với khách.',1;
 END;
 SELECT @status=TrangThai,@rev=CONVERT(varchar(20),PhienBan,2) FROM banan WITH(UPDLOCK,HOLDLOCK) WHERE MaBan=@ban;
 IF @guest=0 AND @phieu IS NULL AND @don=''
 BEGIN
    IF @version IS NULL OR @rev<>@version OR @status<>'Trong' OR @status IS NULL
       OR EXISTS(SELECT 1 FROM donhang WITH(UPDLOCK,HOLDLOCK) WHERE MaBan=@ban AND TrangThaiDon='DangPhucVu')
       OR EXISTS(SELECT 1 FROM datban WHERE MaBan=@ban AND TrangThaiDat='DaXacNhan' AND NgayGioDenDuKien BETWEEN GETDATE() AND DATEADD(hour,2,GETDATE()))
       THROW 50001,N'Bàn đã thay đổi hoặc có lịch đặt. Kiểm tra lại trước khi đồng bộ.',1;
    SET @don='DH'+LEFT(REPLACE(CONVERT(varchar(36),NEWID()),'-',''),28);
    INSERT donhang(MaDonHang,ThoiGianTao,LoaiDon,TrangThaiDon,MaBan,MaNhanVienTao) VALUES(@don,GETDATE(),'TaiCho','DangPhucVu',@ban,@nv);
    UPDATE banan SET TrangThai='DangPhucVu' WHERE MaBan=@ban;
 END;
 IF NOT EXISTS(SELECT 1 FROM donhang WITH(UPDLOCK,HOLDLOCK) WHERE MaDonHang=@don AND MaBan=@ban AND TrangThaiDon='DangPhucVu' AND DonGoc IS NULL)
   THROW 50001,N'Đơn đã đóng hoặc bàn đã đổi khách. Vui lòng kiểm tra lại.',1;
 IF EXISTS(SELECT 1 FROM thanhtoanqr WHERE MaDonHang=@don AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0))
    THROW 50001,N'Bàn đang thanh toán. Vui lòng kiểm tra với thu ngân.',1;
 IF @phieu IS NOT NULL
 BEGIN
   UPDATE GoiTuBan SET TrangThai=1,Nguoi=CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')) WHERE Id=@phieu AND TrangThai=0;
   IF @@ROWCOUNT<>1 THROW 50001,N'Phiếu vừa được xử lý.',1;
   INSERT NhatKy(Nguoi,TacVu,ChiTiet) VALUES(@nv,N'Nhận đơn QR',CONCAT('#',@phieu,N' · ',@don));
 END;
 IF @cart IS NULL OR ISJSON(@cart)<>1 OR LEFT(@cart,1)<>'[' OR (SELECT COUNT(*) FROM OPENJSON(@cart)) NOT BETWEEN 1 AND 40
    THROW 50001,N'Giỏ hàng không hợp lệ.',1;
 DECLARE @rows TABLE(idx int PRIMARY KEY,Mon varchar(20),Qty int,Co varchar(10),Gia decimal(18,2),Tops nvarchar(max),Ten nvarchar(100),
    MoTa nvarchar(500),HeSo decimal(5,2),DinhLuong nvarchar(max),Thieu bit);
 INSERT @rows(idx,Mon,Qty,Co,Gia,Tops)
 SELECT j.[key],a.mon,a.qty,a.size,a.price,a.tops FROM OPENJSON(@cart) j
 CROSS APPLY OPENJSON(j.value) WITH(mon varchar(20),qty int,size varchar(10),price decimal(18,2),tops nvarchar(max) AS JSON) a;
 IF (SELECT COUNT(*) FROM @rows)<>(SELECT COUNT(*) FROM OPENJSON(@cart)) OR EXISTS(SELECT 1 FROM @rows WHERE Mon IS NULL OR Qty IS NULL OR Qty NOT BETWEEN 1 AND 99
    OR (@guest=1 AND Qty>30) OR Co IS NULL OR Gia IS NULL OR Tops IS NULL OR LEFT(Tops,1)<>'[' OR (SELECT COUNT(*) FROM OPENJSON(Tops))>6)
    THROW 50001,N'Kiểm tra món, số lượng, size và topping.',1;
 DECLARE @tops TABLE(idx int,Id int,PRIMARY KEY(idx,Id));
 INSERT @tops SELECT r.idx,TRY_CONVERT(int,t.value) FROM @rows r CROSS APPLY OPENJSON(r.Tops) t;
 IF EXISTS(SELECT 1 FROM @tops x LEFT JOIN CafeTopping t WITH(HOLDLOCK) ON t.Id=x.Id WHERE t.Id IS NULL OR t.Bat=0)
   THROW 50001,N'Topping đã ngừng bán.',1;
 UPDATE r SET Ten=m.TenDoUong,HeSo=s.HeSo,
   MoTa=CASE WHEN m.CoSize=0 THEN N'' ELSE CONCAT(N' · ',s.Co,ISNULL(v.Names,N'')) END,
   Thieu=CASE WHEN NOT EXISTS(SELECT 1 FROM CongThuc WHERE Mon=r.Mon) OR v.Missing>0 THEN 1 ELSE 0 END
 FROM @rows r JOIN CafeMenu m ON m.MaDoUong=r.Mon JOIN CafeSize s ON s.Co=r.Co
 OUTER APPLY(SELECT SUM(t.Gia) Fee,STRING_AGG(CONCAT(N' + ',t.Ten),N'') WITHIN GROUP(ORDER BY t.Id) Names,
    SUM(IIF(t.NL IS NULL,1,0)) Missing FROM @tops x JOIN CafeTopping t ON t.Id=x.Id WHERE x.idx=r.idx) v
 WHERE m.ConHang=1 AND (m.CoSize=1 OR (r.Co='S' AND v.Names IS NULL))
   AND r.Gia=m.GiaBanHienTai+CASE WHEN m.CoSize=1 THEN s.PhuThu ELSE 0 END+ISNULL(v.Fee,0);
 IF EXISTS(SELECT 1 FROM @rows WHERE Ten IS NULL)
    THROW 50001,N'Món hết hàng, giá đã thay đổi hoặc tùy chọn không hợp lệ. Kiểm tra thực đơn mới.',1;
 DECLARE @need TABLE(idx int,NL int,Luong decimal(16,3));
 INSERT @need SELECT r.idx,c.NL,ROUND(c.Luong*CASE WHEN r.MoTa=N'' THEN 1 ELSE r.HeSo END,3) FROM @rows r JOIN CongThuc c WITH(HOLDLOCK) ON c.Mon=r.Mon
 UNION ALL SELECT x.idx,t.NL,t.Luong FROM @tops x JOIN CafeTopping t ON t.Id=x.Id WHERE t.NL IS NOT NULL;
 DECLARE @lock int;
 SELECT @lock=Id FROM NguyenLieu WITH(UPDLOCK,HOLDLOCK) WHERE Id IN (SELECT NL FROM @need);
 IF EXISTS(SELECT 1 FROM @need n JOIN @rows r ON r.idx=n.idx JOIN CafeTon a ON a.Id=n.NL GROUP BY a.Id,a.Con HAVING SUM(n.Luong*r.Qty)>a.Con)
   THROW 50001,N'Không đủ nguyên liệu cho giỏ hàng. Giảm số lượng hoặc đổi món.',1;
 UPDATE r SET DinhLuong=ISNULL((SELECT NL,SUM(Luong) Luong FROM @need n WHERE n.idx=r.idx GROUP BY NL ORDER BY NL FOR JSON PATH),N'[]') FROM @rows r;
 IF @guest=1
 BEGIN
    IF (SELECT COUNT(*) FROM GoiTuBan WHERE Don=@don AND TrangThai=0)>=5 THROW 50001,N'Vui lòng chờ nhân viên nhận phiếu trước.',1;
    INSERT GoiTuBan(Ban,Don,RequestId,GhiChu,GioHang) VALUES(@ban,@don,@req,@note,@cart);
    SET @id=SCOPE_IDENTITY();
    INSERT MonTuBan(Phieu,Mon,SoLuong,Gia,Ten) SELECT @id,Mon,Qty,Gia,Ten+MoTa FROM @rows;
 END
 ELSE
 BEGIN
   INSERT CafeSync(Id,Don,NV) VALUES(@req,@don,@nv);
   INSERT chitietdonhang(MaDonHang,MaDoUong,SoLuong,DonGiaTaiThoiDiemGoi,GhiChuMon,ThanhTien,TuyChon,DinhLuong,ThieuGia)
      SELECT @don,Mon,Qty,Gia,@note,Qty*Gia,MoTa,DinhLuong,Thieu FROM @rows;
 END;
 COMMIT; SELECT @don;
END;
GO
CREATE OR ALTER PROCEDURE dbo.CafeMove @kind varchar(12),@source varchar(30),@other varchar(30),@ban int,@lines nvarchar(max),@nv varchar(20)
AS
BEGIN
 SET NOCOUNT ON; SET XACT_ABORT ON;
 BEGIN TRAN;
 DECLARE @from int,@dest varchar(30),@parent varchar(30),@target int,@lock int;
 SELECT @from=MaBan FROM donhang WHERE MaDonHang=@source;
 SELECT @target=MaBan FROM donhang WHERE MaDonHang=@other;
 SELECT @lock=MaBan FROM banan WITH(UPDLOCK,HOLDLOCK) WHERE MaBan IN (@from,@ban,@target) ORDER BY MaBan;
 SELECT @parent=DonGoc FROM donhang WITH(UPDLOCK,HOLDLOCK) WHERE MaDonHang=@source AND TrangThaiDon='DangPhucVu'
   AND (MaBan=@from OR (MaBan IS NULL AND @from IS NULL));
 IF @@ROWCOUNT<>1 OR @kind NOT IN ('split','share','merge','undo') THROW 50001,N'Đơn không còn khả dụng.',1;
 IF @kind IN ('merge','undo')
 BEGIN
    IF @source=@other OR NOT EXISTS(SELECT 1 FROM donhang WITH(UPDLOCK,HOLDLOCK) WHERE MaDonHang=@other AND MaBan=@target AND TrangThaiDon='DangPhucVu' AND DonGoc IS NULL)
        THROW 50001,N'Bàn đích đã thay đổi.',1;
    IF (@kind='merge' AND (@parent IS NOT NULL OR @from IS NULL)) OR (@kind='undo' AND ISNULL(@parent,'')<>@other)
        THROW 50001,N'Không thể gộp hai đơn này.',1;
    SET @dest=@other;
 END
 ELSE
 BEGIN
    IF @from IS NULL OR @parent IS NOT NULL THROW 50001,N'Hãy thao tác trên đơn gốc.',1;
    IF @kind='split' AND (NOT EXISTS(SELECT 1 FROM banan WHERE MaBan=@ban AND TrangThai='Trong')
       OR EXISTS(SELECT 1 FROM donhang WHERE MaBan=@ban AND TrangThaiDon='DangPhucVu')
       OR EXISTS(SELECT 1 FROM datban WHERE MaBan=@ban AND TrangThaiDat='DaXacNhan' AND NgayGioDenDuKien BETWEEN GETDATE() AND DATEADD(hour,2,GETDATE())))
       THROW 50001,N'Bàn đích đã có khách hoặc sắp có lịch đặt.',1;
    SET @dest='DH'+LEFT(REPLACE(CONVERT(varchar(36),NEWID()),'-',''),28);
 END;
 IF EXISTS(SELECT 1 FROM thanhtoanqr WITH(UPDLOCK,HOLDLOCK) WHERE MaDonHang IN (@source,@dest) AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0))
    OR EXISTS(SELECT 1 FROM GoiTuBan WHERE Don IN (@source,@dest) AND TrangThai=0)
    THROW 50001,N'Xử lý phiếu gọi món hoặc QR thanh toán đang chờ trước.',1;
 IF @kind NOT IN ('undo','share') AND EXISTS(SELECT 1 FROM donhang WHERE DonGoc IN (@source,@dest) AND TrangThaiDon='DangPhucVu')
    THROW 50001,N'Còn hóa đơn riêng đang mở. Hãy thanh toán hoặc nhập lại phần đã tách.',1;
 DECLARE @parts TABLE(Id int PRIMARY KEY,Qty int,OldQty int);
 IF @kind IN ('merge','undo') INSERT @parts SELECT DongId,SoLuong,SoLuong FROM chitietdonhang WHERE MaDonHang=@source;
 ELSE
 BEGIN
   IF ISJSON(@lines)<>1 OR LEFT(@lines,1)<>'[' THROW 50001,N'Dữ liệu tách món không hợp lệ.',1;
   INSERT @parts SELECT id,qty,oldQty FROM OPENJSON(@lines) WITH(id int,qty int,oldQty int);
   IF NOT EXISTS(SELECT 1 FROM @parts) OR EXISTS(SELECT 1 FROM @parts x LEFT JOIN chitietdonhang c ON c.DongId=x.Id AND c.MaDonHang=@source
      WHERE c.DongId IS NULL OR x.Qty IS NULL OR x.OldQty IS NULL OR x.OldQty<>c.SoLuong OR x.Qty NOT BETWEEN 1 AND c.SoLuong)
      THROW 50001,N'Số lượng không phù hợp hoặc đơn vừa thay đổi.',1;
   IF (SELECT SUM(Qty) FROM @parts)>=(SELECT SUM(SoLuong) FROM chitietdonhang WHERE MaDonHang=@source)
      THROW 50001,N'Để lại ít nhất một món trên đơn gốc. Nếu chuyển hết, hãy dùng Chuyển bàn.',1;
   INSERT donhang(MaDonHang,ThoiGianTao,LoaiDon,TrangThaiDon,MaBan,MaNhanVienTao,DonGoc)
      VALUES(@dest,GETDATE(),'TaiCho','DangPhucVu',IIF(@kind='split',@ban,NULL),@nv,IIF(@kind='share',@source,NULL));
   IF @kind='split' UPDATE banan SET TrangThai='DangPhucVu' WHERE MaBan=@ban;
 END;
 -- Consume from the original first. The reservation and kitchen state move together.
 DECLARE @move TABLE(Id int PRIMARY KEY,Qty int,Mon varchar(20),Gia decimal(18,2),Note nvarchar(255),Options nvarchar(500),Recipe nvarchar(max),
    Missing bit,Made int,Stage tinyint,Maker nvarchar(50),NewId int);
 INSERT @move(Id,Qty,Mon,Gia,Note,Options,Recipe,Missing,Made,Stage,Maker)
 SELECT x.Id,x.Qty,c.MaDoUong,c.DonGiaTaiThoiDiemGoi,c.GhiChuMon,c.TuyChon,c.DinhLuong,c.ThieuGia,
    IIF(p.DaPha<x.Qty,p.DaPha,x.Qty),p.TrangThai,p.Nguoi FROM @parts x JOIN chitietdonhang c ON x.Id=c.DongId
    JOIN PhaChe p WITH(UPDLOCK,HOLDLOCK) ON p.DongId=c.DongId;
 IF (SELECT COUNT(*) FROM @move)<>(SELECT COUNT(*) FROM @parts) THROW 50001,N'Thiếu thông tin pha chế. Hãy tải lại.',1;
 UPDATE p SET DaPha=p.DaPha-m.Made FROM PhaChe p JOIN @move m ON m.Id=p.DongId;
 DELETE c FROM chitietdonhang c JOIN @move m ON m.Id=c.DongId WHERE m.Qty=c.SoLuong;
 UPDATE c SET SoLuong=c.SoLuong-m.Qty,ThanhTien=(c.SoLuong-m.Qty)*c.DonGiaTaiThoiDiemGoi
    FROM chitietdonhang c JOIN @move m ON m.Id=c.DongId;
 DECLARE @line int;
 WHILE EXISTS(SELECT 1 FROM @move WHERE NewId IS NULL)
 BEGIN
   SELECT TOP 1 @line=Id FROM @move WHERE NewId IS NULL ORDER BY Id;
   INSERT chitietdonhang(MaDonHang,MaDoUong,SoLuong,DonGiaTaiThoiDiemGoi,GhiChuMon,ThanhTien,TuyChon,DinhLuong,ThieuGia)
     SELECT @dest,Mon,Qty,Gia,Note,Qty*Gia,Options,Recipe,Missing FROM @move WHERE Id=@line;
   UPDATE @move SET NewId=SCOPE_IDENTITY() WHERE Id=@line;
 END;
 UPDATE p SET DaPha=m.Made,TrangThai=CASE WHEN m.Made=m.Qty THEN 2 WHEN m.Stage=1 THEN 1 ELSE 0 END,Nguoi=m.Maker
 FROM PhaChe p JOIN @move m ON m.NewId=p.DongId;
 IF @kind IN ('merge','undo')
 BEGIN
   UPDATE donhang SET TrangThaiDon='DaGop' WHERE MaDonHang=@source;
   UPDATE banan SET TrangThai='Trong' WHERE MaBan=@from;
 END;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet) VALUES(@nv,CASE @kind WHEN 'split' THEN N'Tách bàn' WHEN 'merge' THEN N'Gộp bàn' WHEN 'share' THEN N'Chia hóa đơn' ELSE N'Nhập lại hóa đơn' END,CONCAT(@source,N' → ',@dest));
 COMMIT; SELECT @dest;
END;
GO
COMMIT;
GO
