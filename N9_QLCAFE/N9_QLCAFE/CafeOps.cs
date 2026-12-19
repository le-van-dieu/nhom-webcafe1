using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Globalization;
using System.Linq;
using System.Web;
using System.Web.SessionState;
using System.Web.Script.Serialization;
using static N9_QLCAFE.CafeData;

namespace N9_QLCAFE
{
    public sealed partial class CafeOps : IHttpHandler, IRequiresSessionState
    {
        public bool IsReusable { get { return false; } }
        private HttpContext ctx;
        private string user, employee;
        private bool manager, cashier;
        private static readonly CultureInfo Invariant = CultureInfo.InvariantCulture;
        private string F(string key) => (ctx.Request.Form[key] ?? "").Trim();
        private static void Require(bool ok, string msg="Dữ liệu không hợp lệ.", int status=400)
        { if (!ok) throw new HttpException(status,msg); }
        private string Field(string key,int max=250,bool optional=false)
        {
            string s=F(key);
            Require((optional || s.Length>0) && s.Length<=max,"Kiểm tra trường bắt buộc hoặc độ dài nội dung.");
            return s;
        }
        private decimal Num(string key,bool zero=false,int scale=0)
        {
            decimal n;
            Require(decimal.TryParse(F(key),NumberStyles.AllowDecimalPoint,Invariant,out n) &&
                n>=0 && (zero || n>0) && n<=999999999999m && Math.Round(n,scale)==n,"Số lượng hoặc số tiền không hợp lệ.");
            return n;
        }
        private int Id(string key="id")
        {
            int n; Require(int.TryParse(F(key),out n) && n>0); return n;
        }
        private Guid GuidValue(string key)
        {
            Guid g; Require(Guid.TryParse(F(key),out g) && g!=Guid.Empty,"Mã yêu cầu không hợp lệ."); return g;
        }
        private static object Rows(string sql,params SqlParameter[] parameters)
        {
            var data=Query(sql,parameters);
            return data.AsEnumerable().Select(row=>data.Columns.Cast<DataColumn>().ToDictionary(
                col=>col.ColumnName,col=> row.IsNull(col) ? null : row[col] is DateTime ?
                (object)((DateTime)row[col]).ToString("yyyy-MM-dd HH:mm:ss",Invariant) : row[col])).ToArray();
        }
        private void Reply(object value,int status=200)
        {
            ctx.Response.StatusCode=status;
            ctx.Response.Write(new JavaScriptSerializer {MaxJsonLength=4194304}.Serialize(value));
        }
        public void ProcessRequest(HttpContext context)
        {
            ctx=context;
            ctx.Response.ContentType="application/json";
            ctx.Response.TrySkipIisCustomErrors=true;
            ctx.Response.SuppressFormsAuthenticationRedirect=true;
            ctx.Response.Cache.SetCacheability(HttpCacheability.NoCache);
            ctx.Response.Cache.SetNoStore();
            try
            {
                var request=ctx.Request;
                bool post=request.HttpMethod=="POST";
                Require(post || request.HttpMethod=="GET","Chỉ hỗ trợ GET và POST.",405);
                if(post) Require(request.ContentLength<=32768 && request.Headers["X-Cafe"]=="1","Yêu cầu không hợp lệ.",403);
                string view=post?F("action"):request.QueryString["view"];
                if(post && (view=="menu" || view=="order" || view=="track")) { Guest(view); return; }
                Require(ctx.User.Identity.IsAuthenticated,"Vui lòng đăng nhập lại.",401);
                user=ctx.User.Identity.Name;
                var staff=Query(@"SELECT t.MaNhanVien,t.VaiTro FROM taikhoan t JOIN nhanvien n ON t.MaNhanVien=n.MaNhanVien
                    WHERE t.TenDangNhap=@user AND t.TrangThaiKhoa=0 AND t.DoiMatKhau=0 AND n.TrangThaiLamViec='DangLamViec'",Arg("@user",user));
                Require(staff.Rows.Count==1,"Phiên đăng nhập đã hết.",401);
                employee=(string)staff.Rows[0][0];
                string role=(string)staff.Rows[0][1];
                manager=role=="Admin"||role=="QuanLy";
                cashier=manager || role=="ThuNgan";
                Require(cashier || role=="NhanVien","Bạn không có quyền.",403);
                if(post)
                {
                    Require(ctx.Session["opsCsrf"]!=null && F("csrf")==ctx.Session["opsCsrf"].ToString(),"Tải lại trang trước khi tiếp tục.",403);
                    if (SaleAction(view)) return;
                    Write(view);
                    Reply(new {ok=true});
                }
                else Read(view);
            }
            catch(HttpException ex){Reply(new{error=ex.GetType()==typeof(HttpException)?ex.Message:"Kiểm tra dữ liệu đã nhập."},ex.GetHttpCode());}
            catch(SqlException ex) when(ex.Number==13609 || ex.Number==13607 || ex.Number==515 || ex.Number==8115 || ex.Number==245)
            { Reply(new{error="Kiểm tra lại dữ liệu món, số lượng và số tiền."},400); }
            catch(SqlException ex) when(ex.Number==50001 || ex.Number==2601 || ex.Number==2627 || ex.Number==1205 || ex.Number==547)
            { Reply(new{error=ex.Number==50001?ex.Message:"Dữ liệu vừa thay đổi hoặc đã tồn tại. Hãy tải lại để kiểm tra."},409); }
            catch(Exception ex){Reply(new{error=CafeLog.Error(ex)},500);}
        }
        private void Read(string view)
        {
            if(view=="count"){
                Reply(new{count=Query("SELECT (SELECT COUNT(*) FROM GoiTuBan WHERE TrangThai=0)+(SELECT COUNT(*) FROM PhaChe WHERE TrangThai=0)").Rows[0][0]});
                return;
            }
            var data=new Dictionary<string,object>{{"manager",manager},{"cashier",cashier},{"me",employee}};
            if(ctx.Session["opsCsrf"]==null) ctx.Session["opsCsrf"]=Guid.NewGuid().ToString("N");
            data["csrf"]=ctx.Session["opsCsrf"];
            if(view=="sales"){ Sales(data); } else if(view=="bar"){
                data["requests"]=Rows(@"SELECT g.Id,g.Ngay,g.GhiChu,b.TenBan,m.Ten,m.SoLuong,m.Gia FROM GoiTuBan g JOIN MonTuBan m ON g.Id=m.Phieu
                  JOIN banan b ON b.MaBan=g.Ban WHERE g.TrangThai=0 ORDER BY g.Id,m.Ten");
                data["tickets"]=Rows(@"SELECT TOP 300 p.Id,p.Don,p.Mon,p.SoLuong,p.DaPha,p.GhiChu,p.Ngay,p.TrangThai,p.Nguoi,p.CapNhat,
                  ISNULL(b.TenBan,N'Mang đi') TenBan,u.TenDoUong+p.TuyChon TenDoUong FROM PhaChe p JOIN donhang d ON p.Don=d.MaDonHang
                  JOIN douong u ON p.Mon=u.MaDoUong LEFT JOIN donhang a ON a.MaDonHang=d.DonGoc LEFT JOIN banan b ON COALESCE(d.MaBan,a.MaBan)=b.MaBan
                  WHERE p.TrangThai<2 OR (p.TrangThai=2 AND p.CapNhat>DATEADD(hour,-4,GETDATE())) ORDER BY p.TrangThai,p.CapNhat");
            } else if(view=="shift" && cashier){
                data["shifts"]=Rows("SELECT TOP 60 * FROM TongCa WHERE NV=@nv OR @all=1 ORDER BY CASE WHEN Dong IS NULL THEN 0 ELSE 1 END,Id DESC",Arg("@nv",employee),Arg("@all",manager));
                data["today"]=Rows(@"SELECT n.HoTen,COUNT(*) SoDon,SUM(h.TienPhaiTra) DoanhThu FROM hoadon h
                    JOIN nhanvien n ON n.MaNhanVien=h.MaNhanVienThuNgan WHERE (h.MaNhanVienThuNgan=@nv OR @all=1)
                    AND h.NgayGioThanhToan>=CONVERT(date,GETDATE()) GROUP BY n.MaNhanVien,n.HoTen",Arg("@nv",employee),Arg("@all",manager));
                data["book"]=Rows(@"SELECT TOP 100 s.*,h.TienMatGop FROM SoQuy s LEFT JOIN hoadon h ON h.MaHoaDon=s.HoaDon JOIN CaBan c ON s.CaId=c.Id WHERE c.NV=@nv OR @all=1 ORDER BY s.Id DESC",Arg("@nv",employee),Arg("@all",manager));
                data["pending"]=Rows(@"SELECT MaDonHang,MaThamChieuThanhToan,TienPhaiTra,TienMatGop,HanThanhToan FROM thanhtoanqr WHERE TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0) AND MaNhanVien=@nv",Arg("@nv",employee));
            } else if(view=="reconcile" && cashier){
                data["events"]=Rows(@"SELECT TOP 150 * FROM DoiSoat ORDER BY CASE WHEN XuLy IS NULL AND KetQua NOT IN ('paid','duplicate') THEN 0 ELSE 1 END, Id DESC");
                data["bills"]=Rows(@"SELECT TOP 100 h.MaHoaDon,h.TienPhaiTra,h.TienMatGop,h.NgayGioThanhToan,h.PhuongThucThanhToan,s.Id Hoan FROM hoadon h LEFT JOIN SoQuy s ON s.HoaDon=h.MaHoaDon
                    WHERE @id='' OR h.MaHoaDon=@id ORDER BY h.NgayGioThanhToan DESC",Arg("@id",(ctx.Request.QueryString["bill"]??"").Trim()));
            } else if(view=="audit" && manager){
                data["logs"]=Rows(@"SELECT TOP 250 * FROM NhatKy WHERE Nguoi LIKE @s OR TacVu LIKE @s OR ChiTiet LIKE @s ORDER BY Id DESC",Arg("@s","%"+(ctx.Request.QueryString["q"]??"")+"%"));
            } else if(view=="qr" && manager){
                data["tables"]=Rows("SELECT q.Ban,b.TenBan,k.TenKhuVuc,CONVERT(varchar(36),q.Token) Token FROM QrBan q JOIN banan b ON b.MaBan=q.Ban JOIN khuvuc k ON k.MaKhuVuc=b.MaKhuVuc ORDER BY k.TenKhuVuc,b.TenBan");
            } else if(view=="stock" && manager){
                data["items"]=Rows("SELECT c.*,n.CanhBao FROM CafeTon c JOIN NguyenLieu n ON n.Id=c.Id ORDER BY c.Ten");
                data["sizes"]=Rows(SizeSql);
                data["tops"]=Rows("SELECT t.*,n.Ten NguyenLieu,n.DonVi FROM CafeTopping t LEFT JOIN NguyenLieu n ON t.NL=n.Id ORDER BY t.Id");
                data["available"]=Rows("SELECT MaDoUong,ConHang FROM CafeMenu");
                data["menu"]=Rows(@"SELECT d.MaDoUong,d.TenDoUong,d.GiaBanHienTai,SUM(c.Luong*n.Gia) GiaVon FROM douong d
                    LEFT JOIN CongThuc c ON c.Mon=d.MaDoUong LEFT JOIN NguyenLieu n ON n.Id=c.NL GROUP BY d.MaDoUong,d.TenDoUong,d.GiaBanHienTai ORDER BY d.TenDoUong");
                data["recipes"]=Rows("SELECT c.*,n.Ten,n.DonVi,d.TenDoUong FROM CongThuc c JOIN NguyenLieu n ON n.Id=c.NL JOIN douong d ON d.MaDoUong=c.Mon ORDER BY d.TenDoUong,n.Ten");
                data["moves"]=Rows("SELECT TOP 150 s.*,n.Ten,n.DonVi FROM SoKho s JOIN NguyenLieu n ON n.Id=s.NL ORDER BY s.Id DESC");
            } else if(view=="profit" && manager){
                DateTime start;
                Require(DateTime.TryParseExact(ctx.Request.QueryString["month"]??DateTime.Today.ToString("yyyy-MM"),"yyyy-MM",Invariant,DateTimeStyles.None,out start) && start.Year>=2000 && start.Year<9999);
                data["months"]=Rows(@"WITH m AS (SELECT @date AS Ngay UNION ALL SELECT DATEADD(month,-1,@date))
                  SELECT m.Ngay,h.*,s.* FROM m OUTER APPLY (SELECT COUNT(*) SoDon,ISNULL(SUM(TienPhaiTra),0) DoanhThu,
                  ISNULL(SUM(GiaVon),0) GiaVon,COUNT(CASE WHEN ISNULL(ThieuCongThuc,1)=1 THEN 1 END) Thieu FROM hoadon
                  WHERE NgayGioThanhToan>=m.Ngay AND NgayGioThanhToan<DATEADD(month,1,m.Ngay)) h
                  OUTER APPLY (SELECT ISNULL(SUM(CASE WHEN Loai='Thu' THEN SoTien ELSE 0 END),0) Thu,
                  ISNULL(SUM(CASE WHEN Loai='Chi' THEN SoTien ELSE 0 END),0) Chi,ISNULL(SUM(CASE WHEN Loai='Hoan' THEN SoTien ELSE 0 END),0) Hoan,
                  ISNULL(SUM(CASE WHEN Loai='NhapKho' THEN SoTien ELSE 0 END),0) NhapKho FROM SoQuy
                  WHERE Ngay>=m.Ngay AND Ngay<DATEADD(month,1,m.Ngay)) s ORDER BY m.Ngay DESC",Arg("@date",start));
                data["people"]=Rows(@"SELECT n.HoTen,h.MaNhanVienThuNgan,COUNT(*) SoDon,SUM(h.TienPhaiTra) DoanhThu,SUM(h.GiamGia) GiamGia
                   FROM hoadon h JOIN nhanvien n ON n.MaNhanVien=h.MaNhanVienThuNgan WHERE NgayGioThanhToan>=@date AND NgayGioThanhToan<DATEADD(month,1,@date)
                   GROUP BY n.HoTen,h.MaNhanVienThuNgan ORDER BY DoanhThu DESC",Arg("@date",start));
            } else throw new HttpException(403,"Bạn không có quyền truy cập mục này.");
            Reply(data);
        }

        private const string OpenShift=@"DECLARE @ca int;
            SELECT @ca=Id FROM CaBan WITH (UPDLOCK,HOLDLOCK) WHERE NV=@nv AND Dong IS NULL;
            IF @ca IS NULL THROW 50001,N'Hãy mở ca bán hàng trước.',1; ";
        private void Run(string label,string detail,string sql,params SqlParameter[] args)
        {
            var p=new List<SqlParameter>(args){Arg("@nv",employee),Arg("@actor",user),Arg("@task",label),Arg("@detail",detail)};
            Execute("SET XACT_ABORT ON; BEGIN TRAN; "+sql+@"
                INSERT NhatKy(Nguoi,TacVu,ChiTiet) VALUES(@actor,@task,@detail); COMMIT;",p.ToArray());
        }
        private string Method()
        {
            string method=F("method");Require(method=="TienMat"||method=="ChuyenKhoan");return method;
        }
        private void Write(string action)
        {
            if(action=="make"){
                int stage=Id("stage");Require(stage<=2);
                Run(stage==1?"Bắt đầu pha":"Hoàn thành món","#"+Id(),@"UPDATE PhaChe SET DaPha=CASE WHEN @stage=2 THEN SoLuong ELSE DaPha END,TrangThai=@stage,CapNhat=GETDATE(),Nguoi=@actor
                    WHERE Id=@id AND TrangThai=@stage-1 AND SoLuong=@qty AND LTRIM(RTRIM(ISNULL(GhiChu,N'')))=@note;
                    IF @@ROWCOUNT<>1 THROW 50001,N'Món vừa thay đổi. Hãy kiểm tra lại.',1;",
                    Arg("@stage",stage),Arg("@id",Id()),Arg("@qty",Id("qty")),Arg("@note",Field("note",255,true)));
                return;
            }
            if(action=="reject"){
                Run("Từ chối đơn QR","#"+Id()+" "+Field("reason"),@"UPDATE GoiTuBan SET TrangThai=2,Nguoi=@actor WHERE Id=@id AND TrangThai=0;
                    IF @@ROWCOUNT<>1 THROW 50001,N'Phiếu đã xử lý.',1;",Arg("@id",Id()));return;
            }
            Require(cashier,"Chỉ thu ngân hoặc quản lý được thực hiện.",403);
            if(action=="open"){
                Run("Mở ca",F("amount"),"INSERT CaBan(NV,Dau) VALUES(@nv,@money);",Arg("@money",Num("amount",true)));return;
            }
            if(action=="close"){
                Run("Chốt ca","#"+Id()+" · "+F("amount")+" · "+Field("note",250,true),OpenShift+@"
                  IF @ca<>@id THROW 50001,N'Ca đã thay đổi.',1;
                  IF EXISTS(SELECT 1 FROM thanhtoanqr WITH(UPDLOCK,HOLDLOCK) WHERE CaId=@ca AND TrangThai='ChoThanhToan' AND (HanThanhToan>GETDATE() OR TienMatGop>0))
                    THROW 50001,N'Còn QR chờ thanh toán. Kiểm tra trước khi chốt.',1;
                  DECLARE @expected decimal(18,2)=(SELECT PhaiCo FROM TongCa WHERE Id=@ca);
                  IF @money<>@expected AND @note=N'' THROW 50001,N'Ghi lý do chênh lệch quỹ.',1;
                  UPDATE CaBan SET Dong=GETDATE(),Dem=@money,DuKien=@expected,GhiChu=@note WHERE Id=@ca;",
                  Arg("@id",Id()),Arg("@money",Num("amount",true)),Arg("@note",F("note")));return;
            }
            if(action=="cancelQR"){
                Run("Hủy QR",Field("code",40)+" · "+Field("reason")+(F("returned")=="yes"?" · Đã trả lại tiền mặt":""),@"IF @returned=0 AND EXISTS(SELECT 1 FROM thanhtoanqr WITH(UPDLOCK,HOLDLOCK) WHERE MaThamChieuThanhToan=@code AND TienMatGop>0)
                  THROW 50001,N'Hãy hoàn lại phần tiền mặt trước khi hủy.',1;
                  UPDATE thanhtoanqr SET TrangThai='DaHuy' WHERE MaThamChieuThanhToan=@code AND MaNhanVien=@nv AND TrangThai='ChoThanhToan';
                  IF @@ROWCOUNT<>1 THROW 50001,N'QR đã thay đổi.',1;",Arg("@code",F("code")),Arg("@returned",F("returned")=="yes"));return;
            }
            if(action=="entry"){
                Require(F("type")=="Thu"||F("type")=="Chi");
                Run(F("type"),F("amount")+" · "+Field("note"),OpenShift+@"
                    INSERT SoQuy(CaId,Loai,SoTien,NoiDung,PhuongThuc,Nguoi,RequestId) VALUES(@ca,@type,@money,@note,@method,@actor,@req);",
                    Arg("@type",F("type")),Arg("@money",Num("amount")),Arg("@note",F("note")),Arg("@method",Method()),Arg("@req",GuidValue("request")));return;
            }
            Require(manager,"Chỉ quản lý được thực hiện.",403);
            switch(action)
            {
                case "refund":
                    Run("Ghi nhận hoàn tiền",Field("bill",30)+" · "+Field("reason"),OpenShift+@"
                        INSERT SoQuy(CaId,Loai,SoTien,NoiDung,PhuongThuc,HoaDon,Nguoi,RequestId)
                        SELECT @ca,'Hoan',TienPhaiTra,@note,IIF(PhuongThucThanhToan='KetHop','ChuyenKhoan',PhuongThucThanhToan),MaHoaDon,@actor,@req FROM hoadon WITH(UPDLOCK,HOLDLOCK)
                        WHERE MaHoaDon=@bill AND TienPhaiTra>0;
                        IF @@ROWCOUNT<>1 THROW 50001,N'Không tìm thấy hóa đơn phù hợp.',1;",
                        Arg("@bill",F("bill")),Arg("@note",F("reason")),Arg("@req",GuidValue("request")));break;
                case "resolve":
                    Run("Đối soát","#"+Id()+" · "+Field("reason"),@"UPDATE DoiSoat SET XuLy=@note,Nguoi=@actor,LucXuLy=GETDATE()
                        WHERE Id=@id AND XuLy IS NULL AND KetQua<>'paid';
                        IF @@ROWCOUNT<>1 THROW 50001,N'Giao dịch đã được xử lý.',1;",Arg("@note",F("reason")),Arg("@id",Id()));break;
                case "rotate":
                    Run("Đổi QR bàn","#"+Id(),"UPDATE QrBan SET Token=NEWID() WHERE Ban=@id;",Arg("@id",Id()));break;
                case "item":
                    Run("Thêm nguyên liệu",Field("name",100),@"INSERT NguyenLieu(Ten,DonVi,CanhBao) VALUES(@name,@unit,@min);",
                        Arg("@name",F("name")),Arg("@unit",Field("unit",15)),Arg("@min",Num("min",true,3)));break;
                case "recipe":
                    Run("Định lượng",Field("drink",20)+" · #"+Id()+" · "+F("qty"),@"
                        DELETE CongThuc WHERE Mon=@mon AND NL=@id;
                        IF @qty>0 INSERT CongThuc(Mon,NL,Luong) VALUES(@mon,@id,@qty);",
                        Arg("@mon",F("drink")),Arg("@id",Id()),Arg("@qty",Num("qty",true,3)));break;
                case "stockin":
                case "stocktake":
                    bool buy=action=="stockin";
                    Run(buy?"Nhập kho":"Kiểm kê","#"+Id()+" · "+F("qty")+" · "+Field("note"),(buy?OpenShift:"")+@"
                        DECLARE @before decimal(18,3),@price decimal(18,4);
                        SELECT @before=Ton,@price=Gia FROM NguyenLieu WITH(UPDLOCK,HOLDLOCK) WHERE Id=@id;
                        IF @before IS NULL THROW 50001,N'Không tìm thấy nguyên liệu.',1;
                        DECLARE @delta decimal(18,3)=CASE WHEN @buy=1 THEN @qty ELSE @qty-@before END;
                        UPDATE NguyenLieu SET Ton=Ton+@delta,Gia=CASE WHEN @buy=0 THEN Gia WHEN @before<=0 THEN @money/NULLIF(@qty,0)
                          ELSE (@before*@price+@money)/NULLIF(@before+@qty,0) END WHERE Id=@id;
                        IF EXISTS(SELECT 1 FROM CafeTon WHERE Id=@id AND Con<0) THROW 50001,N'Tồn thực tế thấp hơn lượng đã giữ cho bàn. Kiểm tra các đơn đang mở.',1;
                        INSERT SoKho(NL,Luong,Gia,Sau,Loai,GhiChu,Nguoi,RequestId)
                        SELECT Id,@delta,CASE WHEN @buy=1 THEN @money/NULLIF(@qty,0) ELSE Gia END,Ton,
                            CASE WHEN @buy=1 THEN 'Nhap' ELSE 'KiemKe' END,@note,@actor,@req FROM NguyenLieu WHERE Id=@id;"
                        +(buy?@"INSERT SoQuy(CaId,Loai,SoTien,NoiDung,PhuongThuc,Nguoi,RequestId)
                            VALUES(@ca,'NhapKho',@money,@note,@method,@actor,@req);":""),
                        Arg("@id",Id()),Arg("@buy",buy),Arg("@qty",Num("qty",!buy,3)),Arg("@money",buy?Num("amount"):0m),
                        Arg("@method",buy?Method():""),Arg("@note",F("note")),Arg("@req",GuidValue("request")));break;
                default: throw new HttpException(400,"Thao tác không hợp lệ.");
            }
        }

        private void Guest(string action)
        {
            Guid token=GuidValue("token");
            Require(CafeLog.Allow("menu:"+ctx.Request.UserHostAddress,300,1),"Vui lòng đợi một phút.",429);
            if(action=="menu"){
                var tables=Rows(@"SELECT b.TenBan,d.MaDonHang FROM QrBan q JOIN banan b ON b.MaBan=q.Ban
                    LEFT JOIN donhang d ON d.MaBan=q.Ban AND d.TrangThaiDon='DangPhucVu' WHERE q.Token=@token",Arg("@token",token));
                Require(((Array)tables).Length==1,"Mã bàn không còn hiệu lực.",404);
                var data=new Dictionary<string,object>{{"tables",tables}};
                MenuData(data);Reply(data);return;
            }
            Guid req=GuidValue("request");
            if(action=="track"){
                Reply(new{rows=Rows(@"SELECT g.TrangThai FROM GoiTuBan g JOIN QrBan q ON g.Ban=q.Ban WHERE q.Token=@token AND g.RequestId=@req",Arg("@token",token),Arg("@req",req))});return;
            }
            Require(CafeLog.Allow("order:"+token,10,5),"Bàn gửi quá nhiều lần. Hãy gọi nhân viên.",429);
            PutCart(token,null);
            Reply(new{ok=true});
        }
    }
}
