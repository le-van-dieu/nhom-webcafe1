USE [quanlyquancafe];
GO
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET ARITHABORT ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET NUMERIC_ROUNDABORT OFF;
GO
IF COL_LENGTH('dbo.hoadon', 'MaThamChieuThanhToan') IS NULL
    ALTER TABLE dbo.hoadon ADD MaThamChieuThanhToan varchar(40) NULL;
IF COL_LENGTH('dbo.hoadon', 'NganHangThanhToan') IS NULL
    ALTER TABLE dbo.hoadon ADD NganHangThanhToan varchar(40) NULL;
IF COL_LENGTH('dbo.hoadon', 'TaiKhoanNhanThanhToan') IS NULL
    ALTER TABLE dbo.hoadon ADD TaiKhoanNhanThanhToan varchar(40) NULL;
IF OBJECT_ID('dbo.thanhtoanqr', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.thanhtoanqr(
        MaDonHang varchar(30) NOT NULL PRIMARY KEY,
        MaThamChieuThanhToan varchar(40) NOT NULL UNIQUE,
        TongTienMon decimal(18,2) NOT NULL,
        GiamGia decimal(18,2) NOT NULL,
        TienPhaiTra decimal(18,2) NOT NULL,
        SoDienThoai varchar(15) NULL,
        MaNhanVien varchar(20) NOT NULL,
        MaBan int NULL,
        NganHang varchar(40) NOT NULL,
        TaiKhoanNhan varchar(40) NOT NULL,
        TrangThai varchar(20) NOT NULL,
        NgayTao datetime NOT NULL,
        HanThanhToan datetime NOT NULL,
        MaGiaoDich varchar(100) NULL,
        NgayThanhToan datetime NULL
    );
END;
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID('dbo.thanhtoanqr') AND name='UX_ThanhToanQr_MaGiaoDich')
    CREATE UNIQUE INDEX UX_ThanhToanQr_MaGiaoDich ON dbo.thanhtoanqr(MaGiaoDich) WHERE MaGiaoDich IS NOT NULL;
GO
