-- Only embedded in Debug builds. CafeDemo restricts this to a new dedicated database.
INSERT NguyenLieu(Ten,DonVi,Ton,CanhBao,Gia) VALUES
(N'Cà phê hạt',N'g',1000,100,280),(N'Sữa đặc',N'ml',1000,100,60),(N'Trà',N'g',500,50,200),
(N'Bơ',N'g',1500,200,70),(N'Bánh Tiramisu',N'cái',3,1,18000),(N'Trân châu',N'g',500,100,45),(N'Kem',N'ml',500,50,100);
INSERT CongThuc(Mon,NL,Luong)
SELECT x.Mon,n.Id,x.Luong FROM (VALUES
 ('CF01',N'Cà phê hạt',18),('CF02',N'Cà phê hạt',18),('CF02',N'Sữa đặc',25),
 ('TS01',N'Trà',10),('TS01',N'Sữa đặc',30),('TS02',N'Trà',12),('TS02',N'Sữa đặc',30),
 ('ST01',N'Bơ',120),('ST01',N'Sữa đặc',30),('BN01',N'Bánh Tiramisu',1)) x(Mon,Ten,Luong)
JOIN NguyenLieu n ON n.Ten=x.Ten;
UPDATE t SET NL=n.Id,Luong=IIF(t.Ten=N'Kem',15,30) FROM CafeTopping t JOIN NguyenLieu n ON t.Ten=n.Ten;
UPDATE taikhoan SET DoiMatKhau=0 WHERE TenDangNhap IN ('admin','thungan01','phache01');
CREATE TABLE dbo.CafeDemoReady(VersionNo int PRIMARY KEY);
INSERT dbo.CafeDemoReady VALUES (1);
