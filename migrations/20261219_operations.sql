-- Run after 20261219_sepay_qr.sql, inside the Cafe database.
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
BEGIN TRAN;
IF OBJECT_ID('dbo.thanhtoanqr') IS NULL THROW 50001,N'Chạy migration QR trước.',1;
IF COL_LENGTH('dbo.taikhoan','DoiMatKhau') IS NULL
    ALTER TABLE dbo.taikhoan ADD DoiMatKhau bit NOT NULL DEFAULT(1) WITH VALUES;
IF OBJECT_ID('dbo.CaBan') IS NULL
BEGIN
 CREATE TABLE dbo.CaBan(
   Id int IDENTITY PRIMARY KEY, NV varchar(20) NOT NULL REFERENCES nhanvien(MaNhanVien),
   Mo datetime2 NOT NULL DEFAULT GETDATE(), Dong datetime2 NULL,
   Dau decimal(18,2) NOT NULL CHECK(Dau>=0), Dem decimal(18,2), DuKien decimal(18,2), GhiChu nvarchar(250));
 CREATE UNIQUE INDEX UX_MotCa ON CaBan(NV) WHERE Dong IS NULL;
 ALTER TABLE hoadon ADD CaId int NULL REFERENCES CaBan(Id), GiaVon decimal(18,2) NULL, ThieuCongThuc bit NULL;
 ALTER TABLE thanhtoanqr ADD CaId int NULL REFERENCES CaBan(Id);
 CREATE TABLE dbo.SoQuy(
   Id int IDENTITY PRIMARY KEY, CaId int NOT NULL REFERENCES CaBan(Id),
   Loai varchar(12) NOT NULL CHECK(Loai IN ('Thu','Chi','Hoan','NhapKho')),
   SoTien decimal(18,2) NOT NULL CHECK(SoTien>0), NoiDung nvarchar(250) NOT NULL,
   PhuongThuc varchar(20) NOT NULL CHECK(PhuongThuc IN ('TienMat','ChuyenKhoan')),
   HoaDon varchar(30) NULL REFERENCES hoadon(MaHoaDon), Ngay datetime2 NOT NULL DEFAULT GETDATE(),
   Nguoi nvarchar(50) NOT NULL, RequestId uniqueidentifier UNIQUE NOT NULL);
 CREATE UNIQUE INDEX UX_HoanMotLan ON SoQuy(HoaDon) WHERE HoaDon IS NOT NULL;
 CREATE INDEX IX_QuyCa ON SoQuy(CaId,Ngay);
 CREATE TABLE dbo.NguyenLieu(Id int IDENTITY PRIMARY KEY, Ten nvarchar(100) UNIQUE NOT NULL,
   DonVi nvarchar(15) NOT NULL, Ton decimal(18,3) NOT NULL DEFAULT 0, CanhBao decimal(18,3) NOT NULL,
   Gia decimal(18,4) NOT NULL DEFAULT 0);
 CREATE TABLE dbo.CongThuc(Mon varchar(20) REFERENCES douong(MaDoUong), NL int REFERENCES NguyenLieu(Id),
   Luong decimal(18,3) NOT NULL CHECK(Luong>0), PRIMARY KEY(Mon,NL));
 CREATE TABLE dbo.SoKho(Id int IDENTITY PRIMARY KEY, NL int NOT NULL REFERENCES NguyenLieu(Id),
   Luong decimal(18,3) NOT NULL, Gia decimal(18,4) NOT NULL, Sau decimal(18,3) NOT NULL,
   Loai varchar(12) NOT NULL, GhiChu nvarchar(250), Ngay datetime2 NOT NULL DEFAULT GETDATE(),
   Nguoi nvarchar(50) NOT NULL, HoaDon varchar(30) NULL REFERENCES hoadon(MaHoaDon), RequestId uniqueidentifier NULL);
 CREATE UNIQUE INDEX UX_KhoRequest ON SoKho(RequestId) WHERE RequestId IS NOT NULL;
 CREATE UNIQUE INDEX UX_KhoHoaDon ON SoKho(HoaDon,NL) WHERE HoaDon IS NOT NULL;
 CREATE TABLE dbo.NhatKy(Id bigint IDENTITY PRIMARY KEY, Ngay datetime2 NOT NULL DEFAULT GETDATE(),
   Nguoi nvarchar(80) NOT NULL, TacVu nvarchar(100) NOT NULL, ChiTiet nvarchar(1000) NOT NULL);
 CREATE TABLE dbo.DoiSoat(Id bigint IDENTITY PRIMARY KEY, MaGD varchar(40) NOT NULL UNIQUE,
   MaQR varchar(40) NOT NULL, SoTien decimal(18,2) NOT NULL, KetQua varchar(24) NOT NULL,
   Ngay datetime2 NOT NULL DEFAULT GETDATE(), XuLy nvarchar(250), Nguoi nvarchar(50), LucXuLy datetime2);
 CREATE TABLE dbo.PhaChe(Id int IDENTITY PRIMARY KEY, Don varchar(30) NOT NULL REFERENCES donhang(MaDonHang),
   Mon varchar(20) NOT NULL REFERENCES douong(MaDoUong), SoLuong int NOT NULL, GhiChu nvarchar(255),
   TrangThai tinyint NOT NULL DEFAULT 0, Ngay datetime2 NOT NULL DEFAULT GETDATE(), CapNhat datetime2 DEFAULT GETDATE(),
   Nguoi nvarchar(50), UNIQUE(Don,Mon));
 CREATE INDEX IX_PhaChe ON PhaChe(TrangThai,Ngay);
 CREATE TABLE dbo.QrBan(Ban int PRIMARY KEY REFERENCES banan(MaBan) ON DELETE CASCADE,
   Token uniqueidentifier UNIQUE NOT NULL DEFAULT NEWID());
 INSERT QrBan(Ban) SELECT MaBan FROM banan;
 CREATE TABLE dbo.GoiTuBan(Id int IDENTITY PRIMARY KEY, Ban int NOT NULL, Don varchar(30) NOT NULL,
   Ngay datetime2 NOT NULL DEFAULT GETDATE(), TrangThai tinyint NOT NULL DEFAULT 0,
   RequestId uniqueidentifier NOT NULL UNIQUE,Nguoi nvarchar(50), GhiChu nvarchar(250));
 CREATE TABLE dbo.MonTuBan(Phieu int REFERENCES GoiTuBan(Id), Mon varchar(20), SoLuong int NOT NULL CHECK(SoLuong BETWEEN 1 AND 30),
   Gia decimal(18,2) NOT NULL, Ten nvarchar(100) NOT NULL, PRIMARY KEY(Phieu,Mon));
 CREATE INDEX IX_GoiTuBan ON GoiTuBan(Don,TrangThai,Ngay);
 CREATE INDEX IX_HoaDonNgay ON hoadon(NgayGioThanhToan) INCLUDE(TienPhaiTra,PhuongThucThanhToan);
 CREATE INDEX IX_TrangThaiDon ON donhang(MaBan,TrangThaiDon);
END;
GO
IF COL_LENGTH('dbo.PhaChe','DaPha') IS NULL
BEGIN
 ALTER TABLE PhaChe ADD DaPha int NOT NULL DEFAULT 0 WITH VALUES;
 EXEC(N'UPDATE PhaChe SET DaPha=SoLuong WHERE TrangThai=2');
END;
GO
CREATE OR ALTER VIEW dbo.TongCa AS
 SELECT c.*,n.HoTen,ISNULL(h.SoDon,0) SoDon,ISNULL(h.TienMat,0) TienMat,ISNULL(h.QR,0) QR,
 ISNULL(q.Thu,0) Thu, ISNULL(q.Chi,0) Chi, ISNULL(q.Hoan,0) Hoan,
 c.Dau+ISNULL(h.TienMat,0)+ISNULL(q.BienDong,0) PhaiCo
 FROM CaBan c JOIN nhanvien n ON c.NV=n.MaNhanVien
 OUTER APPLY(SELECT COUNT(*) SoDon,SUM(CASE WHEN PhuongThucThanhToan='TienMat' THEN TienPhaiTra ELSE 0 END) TienMat,
 SUM(CASE WHEN PhuongThucThanhToan='ChuyenKhoan' THEN TienPhaiTra ELSE 0 END) QR FROM hoadon WHERE CaId=c.Id) h
 OUTER APPLY(SELECT SUM(CASE WHEN Loai='Thu' THEN SoTien ELSE 0 END) Thu,
 SUM(CASE WHEN Loai IN ('Chi','NhapKho') THEN SoTien ELSE 0 END) Chi,
 SUM(CASE WHEN Loai='Hoan' THEN SoTien ELSE 0 END) Hoan,
 SUM(CASE WHEN PhuongThuc<>'TienMat' THEN 0 WHEN Loai='Thu' THEN SoTien ELSE -SoTien END) BienDong
 FROM SoQuy WHERE CaId=c.Id) q;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_ThemBan ON dbo.banan AFTER INSERT AS
BEGIN
 SET NOCOUNT ON;
 INSERT QrBan(Ban) SELECT MaBan FROM inserted;
END;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_HoaDon ON dbo.hoadon AFTER INSERT AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM inserted i LEFT JOIN CaBan c WITH(UPDLOCK,HOLDLOCK) ON i.CaId=c.Id
     WHERE c.Id IS NULL OR c.Dong IS NOT NULL OR c.NV<>i.MaNhanVienThuNgan)
    THROW 50001,N'Hãy mở ca bán hàng trước khi thu tiền.',1;
 DECLARE @use TABLE(HD varchar(30), NL int, Luong decimal(18,3), Gia decimal(18,4), PRIMARY KEY(HD,NL));
 INSERT @use SELECT i.MaHoaDon,r.NL,SUM(d.SoLuong*r.Luong),n.Gia FROM inserted i
 JOIN chitietdonhang d ON i.MaDonHang=d.MaDonHang JOIN CongThuc r ON d.MaDoUong=r.Mon
 JOIN NguyenLieu n WITH(UPDLOCK,HOLDLOCK) ON r.NL=n.Id GROUP BY i.MaHoaDon,r.NL,n.Gia;
 UPDATE n SET Ton=Ton-a.Qty FROM NguyenLieu n JOIN (SELECT NL,SUM(Luong) Qty FROM @use GROUP BY NL) a ON n.Id=a.NL;
 INSERT SoKho(NL,Luong,Gia,Sau,Loai,Nguoi,HoaDon)
 SELECT a.NL,-a.Luong,a.Gia,n.Ton,'Ban',i.MaNhanVienThuNgan,a.HD FROM @use a
 JOIN NguyenLieu n ON n.Id=a.NL JOIN inserted i ON i.MaHoaDon=a.HD;
 UPDATE h SET GiaVon=ISNULL((SELECT SUM(Luong*Gia) FROM @use u WHERE u.HD=h.MaHoaDon),0),
 ThieuCongThuc=CASE WHEN EXISTS(SELECT 1 FROM chitietdonhang d WHERE d.MaDonHang=h.MaDonHang AND
   (NOT EXISTS(SELECT 1 FROM CongThuc r WHERE r.Mon=d.MaDoUong) OR EXISTS
    (SELECT 1 FROM CongThuc r JOIN NguyenLieu n ON n.Id=r.NL WHERE r.Mon=d.MaDoUong AND n.Gia=0))) THEN 1 ELSE 0 END
 FROM hoadon h JOIN inserted i ON h.MaHoaDon=i.MaHoaDon;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet) SELECT MaNhanVienThuNgan,N'Thu tiền',CONCAT(MaHoaDon,' · ',PhuongThucThanhToan,' · ',TienPhaiTra,N' đ · Giảm ',GiamGia) FROM inserted;
END;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_GiuHoaDon ON dbo.hoadon INSTEAD OF DELETE AS
BEGIN
 THROW 50001,N'Không được xóa hóa đơn. Hãy ghi nhận hoàn tiền.',1;
END;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_PhaChe ON dbo.chitietdonhang AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 IF EXISTS(SELECT 1 FROM (SELECT MaDonHang FROM inserted UNION SELECT MaDonHang FROM deleted) a
   JOIN hoadon h ON h.MaDonHang=a.MaDonHang)
    THROW 50001,N'Không thể sửa món đã xuất hóa đơn.',1;
 UPDATE p SET SoLuong=ISNULL(i.SoLuong,0),GhiChu=LTRIM(RTRIM(COALESCE(i.GhiChuMon,N''))),CapNhat=GETDATE(),
   DaPha=CASE WHEN ISNULL(i.SoLuong,0)<p.DaPha THEN ISNULL(i.SoLuong,0) ELSE p.DaPha END,
   Nguoi=CASE WHEN p.TrangThai=2 AND i.SoLuong>p.DaPha THEN NULL ELSE p.Nguoi END,
   TrangThai=CASE WHEN i.MaDonHang IS NULL THEN 3 WHEN i.SoLuong<=p.DaPha THEN 2 WHEN p.TrangThai=1 THEN 1 ELSE 0 END
 FROM PhaChe p JOIN (SELECT MaDonHang,MaDoUong FROM inserted UNION SELECT MaDonHang,MaDoUong FROM deleted) x
 ON p.Don=x.MaDonHang AND p.Mon=x.MaDoUong LEFT JOIN inserted i ON i.MaDonHang=x.MaDonHang AND i.MaDoUong=x.MaDoUong;
 INSERT PhaChe(Don,Mon,SoLuong,GhiChu)
 SELECT MaDonHang,MaDoUong,SoLuong,GhiChuMon FROM inserted i WHERE NOT EXISTS(SELECT 1 FROM PhaChe WHERE Don=i.MaDonHang AND Mon=i.MaDoUong);
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Chỉnh món',
 CONCAT(COALESCE(i.MaDonHang,d.MaDonHang),' · ',COALESCE(i.MaDoUong,d.MaDoUong),' · ',ISNULL(d.SoLuong,0),N' → ',ISNULL(i.SoLuong,0),
 N' · ',ISNULL(i.GhiChuMon,N''),N' ',CONVERT(nvarchar(250),SESSION_CONTEXT(N'reason')))
 FROM inserted i FULL JOIN deleted d ON d.MaDonHang=i.MaDonHang AND d.MaDoUong=i.MaDoUong;
END;
GO
INSERT PhaChe(Don,Mon,SoLuong,GhiChu)
 SELECT c.MaDonHang,c.MaDoUong,c.SoLuong,c.GhiChuMon FROM chitietdonhang c JOIN donhang d ON c.MaDonHang=d.MaDonHang
 WHERE d.TrangThaiDon='DangPhucVu' AND NOT EXISTS(SELECT 1 FROM PhaChe WHERE Don=c.MaDonHang AND Mon=c.MaDoUong);
GO
CREATE OR ALTER TRIGGER dbo.Cafe_Gia ON dbo.douong AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Cập nhật menu',
 CONCAT(COALESCE(i.TenDoUong,d.TenDoUong),N' · ',d.GiaBanHienTai,N' → ',i.GiaBanHienTai,N' · ',i.TrangThaiKinhDoanh)
 FROM inserted i FULL JOIN deleted d ON i.MaDoUong=d.MaDoUong;
END;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_Don ON dbo.donhang AFTER INSERT,UPDATE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Đơn hàng',
 CONCAT(i.MaDonHang,N' · Bàn ',d.MaBan,N' → ',i.MaBan,N' · ',i.TrangThaiDon)
 FROM inserted i LEFT JOIN deleted d ON i.MaDonHang=d.MaDonHang;
 UPDATE g SET TrangThai=3 FROM GoiTuBan g JOIN inserted i ON i.MaDonHang=g.Don
 WHERE g.TrangThai=0 AND (i.TrangThaiDon<>'DangPhucVu' OR i.MaBan<>g.Ban);
END;
GO
CREATE OR ALTER TRIGGER dbo.Cafe_TaiKhoan ON dbo.taikhoan AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Tài khoản',
 CONCAT(COALESCE(i.TenDangNhap,d.TenDangNhap),N' · ',d.VaiTro,N' → ',i.VaiTro,N' · Khóa ',i.TrangThaiKhoa)
 FROM inserted i FULL JOIN deleted d ON i.TenDangNhap=d.TenDangNhap;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_khachhang ON dbo.khachhang AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Khách hàng',
 CONCAT(CASE WHEN i.MaKhachHang IS NULL THEN N'Xóa' WHEN d.MaKhachHang IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaKhachHang,d.MaKhachHang)) FROM inserted i FULL JOIN deleted d ON i.MaKhachHang=d.MaKhachHang;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_datban ON dbo.datban AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Đặt bàn',
 CONCAT(CASE WHEN i.MaDatBan IS NULL THEN N'Xóa' WHEN d.MaDatBan IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaDatBan,d.MaDatBan)) FROM inserted i FULL JOIN deleted d ON i.MaDatBan=d.MaDatBan;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_nhanvien ON dbo.nhanvien AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Nhân sự',
 CONCAT(CASE WHEN i.MaNhanVien IS NULL THEN N'Xóa' WHEN d.MaNhanVien IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaNhanVien,d.MaNhanVien)) FROM inserted i FULL JOIN deleted d ON i.MaNhanVien=d.MaNhanVien;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_banan ON dbo.banan AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Bàn',
 CONCAT(CASE WHEN i.MaBan IS NULL THEN N'Xóa' WHEN d.MaBan IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaBan,d.MaBan)) FROM inserted i FULL JOIN deleted d ON i.MaBan=d.MaBan;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_danhmuc ON dbo.danhmuc AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Danh mục',
 CONCAT(CASE WHEN i.MaDanhMuc IS NULL THEN N'Xóa' WHEN d.MaDanhMuc IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaDanhMuc,d.MaDanhMuc)) FROM inserted i FULL JOIN deleted d ON i.MaDanhMuc=d.MaDanhMuc;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_khuvuc ON dbo.khuvuc AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Khu vực',
 CONCAT(CASE WHEN i.MaKhuVuc IS NULL THEN N'Xóa' WHEN d.MaKhuVuc IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaKhuVuc,d.MaKhuVuc)) FROM inserted i FULL JOIN deleted d ON i.MaKhuVuc=d.MaKhuVuc;
END;
GO

CREATE OR ALTER TRIGGER dbo.Cafe_Audit_chucvu ON dbo.chucvu AFTER INSERT,UPDATE,DELETE AS
BEGIN
 SET NOCOUNT ON;
 INSERT NhatKy(Nguoi,TacVu,ChiTiet)
 SELECT COALESCE(CONVERT(nvarchar(50),SESSION_CONTEXT(N'actor')),N'Hệ thống'),N'Chức vụ',
 CONCAT(CASE WHEN i.MaChucVu IS NULL THEN N'Xóa' WHEN d.MaChucVu IS NULL THEN N'Thêm' ELSE N'Cập nhật' END,
 N' #',COALESCE(i.MaChucVu,d.MaChucVu)) FROM inserted i FULL JOIN deleted d ON i.MaChucVu=d.MaChucVu;
END;
GO
COMMIT;
GO
