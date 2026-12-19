using System;
using System.Collections.Generic;
using static N9_QLCAFE.CafeData;

namespace N9_QLCAFE
{
    public sealed partial class CafeOps
    {
        private const string SizeSql = "SELECT * FROM CafeSize ORDER BY CASE Co WHEN 'S' THEN 1 WHEN 'M' THEN 2 ELSE 3 END";

        private static void MenuData(Dictionary<string,object> data)
        {
            data["sizes"]=Rows(SizeSql);
            data["tops"]=Rows(@"SELECT t.Id,t.Ten,t.Gia,CAST(IIF(t.NL IS NULL OR n.Con>=t.Luong,1,0) AS bit) ConHang
                FROM CafeTopping t LEFT JOIN CafeTon n ON t.NL=n.Id WHERE t.Bat=1 ORDER BY t.Id");
            data["menu"]=Rows(@"SELECT m.*,
                CAST(IIF(EXISTS(SELECT 1 FROM CongThuc c JOIN CafeTon n ON c.NL=n.Id CROSS JOIN CafeSize s
                  WHERE c.Mon=m.MaDoUong AND s.Co='M' AND ROUND(c.Luong*s.HeSo,3)>n.Con),0,1) AS bit) CoM,
                CAST(IIF(EXISTS(SELECT 1 FROM CongThuc c JOIN CafeTon n ON c.NL=n.Id CROSS JOIN CafeSize s
                  WHERE c.Mon=m.MaDoUong AND s.Co='L' AND ROUND(c.Luong*s.HeSo,3)>n.Con),0,1) AS bit) CoL
                FROM CafeMenu m ORDER BY TenDanhMuc,TenDoUong");
        }

        private void Sales(Dictionary<string,object> data)
        {
            MenuData(data);
            data["tables"]=Rows(@"SELECT b.MaBan,k.TenKhuVuc+N' · '+b.TenBan TenBan,d.MaDonHang,
                CONVERT(varchar(20),b.PhienBan,2) PhienBan FROM banan b JOIN khuvuc k ON k.MaKhuVuc=b.MaKhuVuc
                LEFT JOIN donhang d ON b.MaBan=d.MaBan AND d.TrangThaiDon='DangPhucVu'
                WHERE d.MaDonHang IS NOT NULL OR (b.TrangThai='Trong' AND NOT EXISTS(SELECT 1 FROM datban r
                WHERE r.MaBan=b.MaBan AND r.TrangThaiDat='DaXacNhan' AND r.NgayGioDenDuKien BETWEEN GETDATE() AND DATEADD(hour,2,GETDATE())))
                ORDER BY k.TenKhuVuc,b.TenBan");
            if(cashier) data["pending"]=Rows(@"SELECT MaDonHang,TienMatGop,TienPhaiTra,
                IIF(HanThanhToan<=GETDATE(),1,0) QuaHan FROM thanhtoanqr
                WHERE MaDonHang=@don AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0)",
                Arg("@don",ctx.Request.QueryString["don"]??""));
            data["shares"]=Rows(@"SELECT d.MaDonHang,d.DonGoc,ISNULL(SUM(c.ThanhTien),0) Tong FROM donhang d
                LEFT JOIN chitietdonhang c ON c.MaDonHang=d.MaDonHang
                WHERE d.DonGoc IS NOT NULL AND d.TrangThaiDon='DangPhucVu' GROUP BY d.MaDonHang,d.DonGoc,d.ThoiGianTao ORDER BY d.ThoiGianTao");
            data["lines"]=Rows(@"SELECT c.DongId,c.SoLuong,c.DonGiaTaiThoiDiemGoi Gia,u.TenDoUong+c.TuyChon Ten,c.GhiChuMon
                FROM chitietdonhang c JOIN douong u ON u.MaDoUong=c.MaDoUong JOIN donhang d ON d.MaDonHang=c.MaDonHang
                WHERE c.MaDonHang=@don AND d.TrangThaiDon='DangPhucVu' ORDER BY c.DongId",Arg("@don",ctx.Request.QueryString["don"]??""));
        }

        private string PutCart(Guid? token,int? ticket)
        {
            bool staff=!token.HasValue && !ticket.HasValue;
            if(staff) Require(Field("me",20)==employee,"Đăng nhập đúng nhân viên đã lưu đơn.",403);
            var rows=Query(@"EXEC dbo.CafeCart @cart,@don,@ban,@token,@req,@nv,@note,@ticket,@ver",
                Arg("@cart",ticket.HasValue?"[]":Field("items",22000)),
                Arg("@don",Field("order",30,!token.HasValue)),Arg("@ban",staff?Id("table"):0),
                Arg("@token",token),Arg("@req",ticket.HasValue?Guid.NewGuid():GuidValue("request")),
                Arg("@nv",employee),Arg("@note",Field("note",200,true)),Arg("@ticket",ticket),Arg("@ver",Field("version",20,true)));
            return Convert.ToString(rows.Rows[0][0]);
        }

        private bool SaleAction(string action)
        {
            switch(action){
#if DEBUG
                case "demoQR":
                    Require(CafeDemo.Enabled && ctx.Request.IsLocal && cashier,"Chỉ dành cho thu ngân ở bản thử.",403);
                    Require(SePayWebhook.Simulate(Field("code",40),employee),"Mã đã hết hạn hoặc không thuộc ca hiện tại.",409);
                    break;
#endif
                case "cart": case "approve":
                    Reply(new{ok=true,order=PutCart(null,action=="approve"?(int?)Id():null)});return true;
                case "move":
                    string kind=Field("kind",12);
                    Require(kind=="merge" || kind=="split" || kind=="share" || kind=="undo");
                    var target=Query("EXEC dbo.CafeMove @kind,@src,@other,@ban,@lines,@nv",
                        Arg("@kind",kind),Arg("@src",Field("order",30)),Arg("@other",Field("other",30,true)),
                        Arg("@ban",kind=="split"?Id("table"):0),Arg("@lines",Field("lines",21000)),Arg("@nv",employee));
                    Reply(new{ok=true,order=target.Rows[0][0]});return true;
                case "size":
                    Require(manager,"Chỉ quản lý được sửa giá.",403);
                    decimal factor=Num("factor",false,2);
                    Require((F("size")=="M"||F("size")=="L") && factor>=1 && factor<=10 && Num("amount",true)<=99999999,
                        "Hệ số từ 1 đến 10 và phụ thu tối đa 99.999.999 đ.");
                    Run("Sửa size",F("size")+" · "+F("amount")+" · ×"+factor,
                        "UPDATE CafeSize SET PhuThu=@fee,HeSo=@factor WHERE Co=@size;",
                        Arg("@fee",Num("amount",true)),Arg("@factor",factor),Arg("@size",F("size")));break;
                case "topping":
                    Require(manager,"Chỉ quản lý được sửa topping.",403);
                    decimal qty=Num("qty",true,3);
                    int nl=F("nl")=="0"?0:Id("nl");
                    Require((nl==0)==(qty==0) && Num("amount",true)<=99999999,"Chọn nguyên liệu kèm định lượng dương hoặc để định lượng bằng 0. Kiểm tra giá.");
                    Run("Topping",Field("name",50)+" · "+F("amount")+" · "+F("enabled"),@"
                        IF @id=0 INSERT CafeTopping(Ten,Gia,NL,Luong,Bat) VALUES(@name,@fee,NULLIF(@nl,0),@qty,@bat);
                        ELSE UPDATE CafeTopping SET Ten=@name,Gia=@fee,NL=NULLIF(@nl,0),Luong=@qty,Bat=@bat WHERE Id=@id;",
                        Arg("@id",F("id")==""?0:Id()),Arg("@name",F("name")),Arg("@fee",Num("amount",true)),
                        Arg("@nl",nl),Arg("@qty",qty),Arg("@bat",F("enabled")=="1"));break;
                default:return false;
            }
            Reply(new{ok=true});return true;
        }
    }
}
