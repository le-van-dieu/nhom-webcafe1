(() => {
'use strict';
const $=id=>document.getElementById(id), app=$('ops'), body=$('opBody'), dlg=$('opDialog');
const query=new URLSearchParams(location.search), tab=query.get('tab')||'bar';
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const num=n=>Number(n||0).toLocaleString('vi-VN',{maximumFractionDigits:3}), money=n=>num(n)+' đ';
const uid=()=>crypto.randomUUID?crypto.randomUUID():'10000000-1000-4000-8000-100000000000'.replace(/[018]/g,c=>(c^crypto.getRandomValues(new Uint8Array(1))[0]&15>>c/4).toString(16));
const button=(txt,act,id='',cls='')=>`<button type="button" data-act="${act}" data-id="${esc(id)}" class="${cls}">${esc(txt)}</button>`;
const pill=(t,w=false)=>`<span class="pill ${w?'warn':''}">${esc(t)}</span>`;
const label=(t,v,lead=false)=>`<div class="stat ${lead?'lead':''}"><span class="muted">${esc(t)}</span><strong>${esc(v)}</strong></div>`;
const cards=(...v)=>'<div class="cards">'+v.join('')+'</div>';
const panel=(title,inside,actions='')=>`<section class="panel"><div class="op-title"><h2>${esc(title)}</h2><div class="op-actions">${actions}</div></div>${inside}</section>`;
const empty=t=>`<div class="empty">${esc(t||'Chưa có dữ liệu.')}</div>`;
const table=(headers,rows)=>rows.length?`<div class="scroll"><table><thead><tr>${headers.split('|').map(x=>'<th>'+esc(x)+'</th>').join('')}</tr></thead><tbody>${rows.map(r=>'<tr>'+r.map(c=>'<td>'+c+'</td>').join('')+'</tr>').join('')}</tbody></table></div>`:empty();
const wrap=v=>'<div style="white-space:normal;min-width:150px;overflow-wrap:anywhere">'+esc(v)+'</div>';
const date=v=>v?v.slice(8,10)+'/'+v.slice(5,7)+'/'+v.slice(0,4)+' '+v.slice(11,16):'—';
const methods={TienMat:'Tiền mặt',ChuyenKhoan:'Chuyển khoản'}, types={Thu:'Thu khác',Chi:'Chi phí',Hoan:'Hoàn tiền',NhapKho:'Nhập kho'};
const names={bar:'Quầy pha chế',shift:'Ca bán & Sổ quỹ',reconcile:'Đối soát & Hoàn tiền',audit:'Nhật ký',stock:'Kho & Công thức',profit:'Lợi nhuận',qr:'Mã QR bàn'};
const message=(t,ok=false)=>{const el=$('opAlert');el.textContent=t;el.className=ok?'ok':'';el.hidden=!t};
let data={},working=false,loading=false,prior='',currentShift=null;
let submitDialog=null;
async function api(view,values){
 const config={cache:'no-store',headers:{'X-Cafe':'1'},signal:AbortSignal.timeout(18000)};
 let url='CafeOps.ashx';
 if(values){config.method='POST';config.body=new URLSearchParams({...values,action:view,csrf:data.csrf||''});}
 else{const params=new URLSearchParams(query);params.set('view',view);url+='?'+params;}
 const response=await fetch(url,config);
 const result=await response.json().catch(()=>({error:'Máy chủ chưa sẵn sàng. Hãy tải lại.'}));
 if(!response.ok||result.error)throw new Error(result.error||'Phiên làm việc đã hết.');
 return result;
}
const input=(key,text,kind='text',attr='')=>`<label>${esc(text)}<input name="${key}" type="${kind}" ${attr} ${attr.includes('data-optional')?'':'required'}></label>`;
const amount=(t='Số tiền (đ)',min=1)=>input('amount',t,'number',`min="${min}" max="999999999999" step="1"`);
const quantity=(t,min='0.001')=>input('qty',t,'number',`min="${min}" step="0.001"`);
const note=(t='Nội dung',optional=false)=>input('note',t,'text','maxlength="250" '+(optional?'data-optional':''));
const reason=input('reason','Lý do / cách xử lý','text','maxlength="250"');
const select=(key,label,list)=>`<label>${esc(label)}<select required name="${key}">${Object.entries(list).map(([k,v])=>`<option value="${esc(k)}">${esc(v)}</option>`).join('')}</select></label>`;
const payLabel=(r,total)=>r.TienMatGop>0?money(r.TienMatGop)+' mặt + '+money(total-r.TienMatGop)+' QR':methods[r.PhuongThucThanhToan||r.PhuongThuc];
const method=select('method','Phương thức',methods);
function dialog(title,html,caption,callback){
 dlg.innerHTML=`<div class="op-title"><h2 id="dialogTitle">${esc(title)}</h2>${button('Đóng','dismiss','','soft')}</div>${html}<p id="formError" class="bad mb-2" role="alert"></p><div class="op-actions">${button(caption,'submit')}</div>`;
 submitDialog=callback;dlg.showModal();
}
function form(action,title,html,values={},caption='Lưu'){
 const request=uid();
 dialog(title,html,caption,async fields=>{
   await api(action,{...values,...fields,request});dlg.close();message('Đã lưu thay đổi.',true);await refresh();
 });
}
function bar(){
 const groups=new Map();
 for(const r of data.requests){if(!groups.has(r.Id))groups.set(r.Id,[]);groups.get(r.Id).push(r)}
 let pending=[...groups.values()].map(rows=>{
   const r=rows[0];
   return `<article class="ticket"><div class="op-row"><h3>${esc(r.TenBan)} · #${r.Id}</h3>${pill(r.Ngay.slice(11,16),true)}</div>${rows.map(m=>`<div>${m.SoLuong} × ${esc(m.Ten)}</div>`).join('')}<p>${esc(r.GhiChu)}</p><b>${money(rows.reduce((s,m)=>s+m.Gia*m.SoLuong,0))}</b><div class="op-actions">${button('Nhận đơn','approve',r.Id)}${button('Từ chối','reject',r.Id,'danger')}</div></article>`;
 }).join('');
 const lanes=['Chờ pha','Đang pha','Đã xong · 4 giờ qua'].map((name,i)=>{
    const rows=data.tickets.filter(t=>t.TrangThai===i);
    return `<div class="lane"><h2>${name} ${pill(rows.length)}</h2>${rows.map(t=>`<article class="ticket"><div class="op-row"><b>${esc(t.TenBan)}</b><span class="muted">#${t.Id} · ${t.CapNhat.slice(11,16)}</span></div><h3>${i===2?t.SoLuong:t.SoLuong-t.DaPha} × ${esc(t.TenDoUong)}</h3>${i!==2&&t.DaPha?'<div class="muted">Đã pha '+t.DaPha+' phần trước đó</div>':''}<p>${esc(t.GhiChu)}</p><div class="op-row"><span class="muted">${esc(t.Nguoi||'Chưa nhận')}</span>${i<2?button(i?'Hoàn thành':'Bắt đầu','make',t.Id):pill('Đã pha')}</div></article>`).join('')||empty('Không có món')}</div>`;
 }).join('');
 return (pending?panel('Khách gọi tại bàn · '+groups.size+' phiếu chờ duyệt','<div class="tiles">'+pending+'</div>'):'')+'<div class="board">'+lanes+'</div>';
}
function shifts(){
 const c=currentShift=data.shifts.find(s=>s.NV===data.me&&!s.Dong);
 const tools=c?button('Ghi thu / chi','entry')+button('Chốt ca','close',c.Id,'soft'):button('Mở ca','open');
 const summary=c?cards(label('Quỹ phải có',money(c.PhaiCo),true),label('Tiền mặt',money(c.TienMat)),label('Chuyển khoản',money(c.QR)),label('Hóa đơn',c.SoDon))+
 `<div class="muted">Đầu ca ${money(c.Dau)} · Thu khác ${money(c.Thu)} · Chi và nhập kho ${money(c.Chi)} · Hoàn ${money(c.Hoan)}</div>`:'<p class="muted">Nhập tiền mặt đầu ca trước khi thu tiền bán hàng.</p>';
 return panel(c?'Ca #'+c.Id+' · '+c.HoTen+' · '+date(c.Mo):'Bạn chưa mở ca',summary,tools)+
 (data.pending.length?panel('QR chờ thanh toán · Tiền mặt tạm giữ '+money(data.pending.reduce((n,r)=>n+r.TienMatGop,0)),table('Đơn|QR cần thu|Đã nhận mặt|Hết hạn|',data.pending.map(r=>['<a href="GoiMonThanhToan.aspx?don='+encodeURIComponent(r.MaDonHang)+'">'+esc(r.MaDonHang)+'</a>',money(r.TienPhaiTra),money(r.TienMatGop),date(r.HanThanhToan),button('Hủy QR','cancelQR',r.MaThamChieuThanhToan,'danger')]))):'')+
 panel('Lịch sử ca',table('Ca|Nhân viên|Mở ca|Chốt ca|Hóa đơn|Doanh thu|Chênh lệch|',data.shifts.map(r=>['#'+r.Id,esc(r.HoTen),date(r.Mo),r.Dong?date(r.Dong):pill('Đang mở'),r.SoDon,money(r.TienMat+r.QR),r.Dong?money(r.Dem-r.DuKien):'—',button('In ca','printShift',r.Id,'soft')])))+
 panel('Doanh thu hôm nay theo thu ngân',table('Nhân viên|Số hóa đơn|Doanh thu trước hoàn',data.today.map(r=>[esc(r.HoTen),r.SoDon,money(r.DoanhThu)])))+
 panel('Sổ quỹ gần đây',table('Thời gian|Ca|Loại|Số tiền|Phương thức|Nội dung|Người ghi',data.book.map(r=>[date(r.Ngay),r.CaId,types[r.Loai],money(r.SoTien),payLabel(r,r.SoTien),wrap(r.NoiDung),esc(r.Nguoi)])));
}
function slip(id){
 const s=data.shifts.find(x=>x.Id==id);
 const block=document.createElement('section');block.className='slip';
 block.innerHTML=panel('Mộc Café · Phiếu ca #'+s.Id,table('Khoản mục|Giá trị',[
 ['Nhân viên',esc(s.HoTen)],['Mở ca',date(s.Mo)],['Chốt ca',date(s.Dong)],['Hóa đơn',s.SoDon],
 ['Tiền đầu ca',money(s.Dau)],['Bán tiền mặt',money(s.TienMat)],['Bán chuyển khoản',money(s.QR)],['Thu khác',money(s.Thu)],['Chi và nhập kho',money(s.Chi)],['Hoàn tiền',money(s.Hoan)],['Quỹ phải có',money(s.DuKien??s.PhaiCo)],['Thực đếm',s.Dong?money(s.Dem):'—'],['Chênh lệch',s.Dong?money(s.Dem-s.DuKien):'—'],['Ghi chú',wrap(s.GhiChu)]]));
 body.appendChild(block);body.classList.add('only-slip');window.print();block.remove();body.classList.remove('only-slip');
}
function reconcile(){
 const states={paid:'Đã thu',extra:'Chuyển thêm',expired:'Quá hạn',review:'Cần kiểm tra',unmatched:'Không khớp mã',wrongAccount:'Sai tài khoản',duplicate:'Gửi lại'};
 return panel('Giao dịch SePay',table('Nhận lúc|ID|Mã QR|Tiền vào|Kết quả|Xử lý',data.events.map(r=>[date(r.Ngay),esc(r.MaGD),esc(r.MaQR),money(r.SoTien),pill(states[r.KetQua]||r.KetQua,r.KetQua!=='paid'&&!r.XuLy),r.XuLy?wrap(r.Nguoi+' · '+r.XuLy):data.manager&&r.KetQua!=='paid'?button('Ghi xử lý','resolve',r.Id,'soft'):'—'])))+
 panel('Tra cứu hóa đơn',table('Hóa đơn|Thời gian|Tổng thu|Phương thức|Trạng thái',data.bills.map(r=>[`<a href="GoiMonThanhToan.aspx?hoaDon=${encodeURIComponent(r.MaHoaDon)}">${esc(r.MaHoaDon)}</a>`,date(r.NgayGioThanhToan),money(r.TienPhaiTra),payLabel(r,r.TienPhaiTra),r.Hoan?pill('Đã hoàn',true):data.manager?button('Ghi hoàn tiền','refund',r.MaHoaDon,'danger'):pill('Đã thu')])),search('bill','Mã hóa đơn'));
}
function search(name,hint){return `<div class="formrow"><input id="searchField" placeholder="${hint}" value="${esc(query.get(name))}" />${button('Tìm','search',name,'soft')}</div>`}
function stock(){
 const low=data.items.filter(r=>r.Con<=r.CanhBao);
 return cards(label('Giá trị tồn theo giá vốn',money(data.items.reduce((s,r)=>s+r.Ton*r.Gia,0)),true),label('Nguyên liệu',data.items.length),label('Cần nhập thêm',low.length),label('Món thiếu công thức',data.menu.filter(m=>m.GiaVon==null).length))+
 (low.length?'<div class="notice warn">Cần kiểm tra tồn · '+low.map(x=>esc(x.Ten)).join(', ')+'</div>':'')+
 panel('Tồn kho',table('Nguyên liệu|Tồn|Đã giữ|Còn dùng|Ngưỡng|Giá vốn / đơn vị|Thao tác',data.items.map(r=>[esc(r.Ten),pill(num(r.Ton)+' '+r.DonVi,r.Con<=r.CanhBao),num(r.Giu),num(r.Con),num(r.CanhBao),money(r.Gia),button('Nhập','stockin',r.Id,'soft')+' '+button('Kiểm kê','stocktake',r.Id,'soft')])),button('Thêm nguyên liệu','item'))+
 panel('Size đồ uống',table('Size|Phụ thu|Hệ số công thức|',data.sizes.map(r=>[r.Co,money(r.PhuThu),'× '+num(r.HeSo),r.Co==='S'?'Giá gốc':button('Chỉnh sửa','size',r.Co,'soft')])))+
 panel('Topping',table('Tên|Phụ thu|Nguyên liệu / phần|Trạng thái|',data.tops.map(r=>[esc(r.Ten),money(r.Gia),r.NL?esc(r.NguyenLieu)+' · '+num(r.Luong)+' '+esc(r.DonVi):'Chưa liên kết',pill(r.Bat?'Đang bán':'Ngừng bán',!r.Bat),button('Chỉnh sửa','topping',r.Id,'soft')])),button('Thêm topping','topping'))+
 panel('Công thức từng món',table('Món|Trạng thái|Định lượng mỗi phần|Giá bán|Giá vốn|',data.menu.map(m=>[esc(m.TenDoUong),({true:pill('Còn hàng'),false:pill('Thiếu nguyên liệu',true)})[data.available.find(r=>r.MaDoUong===m.MaDoUong)?.ConHang]||'Ngừng bán',wrap(data.recipes.filter(x=>x.Mon===m.MaDoUong).map(r=>r.Ten+' '+num(r.Luong)+' '+r.DonVi).join(', ')||'Chưa thiết lập'),money(m.GiaBanHienTai),m.GiaVon==null?'—':money(m.GiaVon),button('Định lượng','recipe',m.MaDoUong,'soft')])))+
 panel('Lịch sử biến động',table('Thời gian|Nguyên liệu|Nguồn|Thay đổi|Tồn sau|Chi tiết|Người ghi',data.moves.map(r=>[date(r.Ngay),esc(r.Ten),({Nhap:'Nhập',KiemKe:'Kiểm kê',Ban:'Bán'})[r.Loai],num(r.Luong)+' '+esc(r.DonVi),num(r.Sau),wrap(r.GhiChu||r.HoaDon),esc(r.Nguoi)])));
}
function profit(){
 const [a,b]=data.months, net=r=>r.DoanhThu-r.Hoan-r.GiaVon+r.Thu-r.Chi;
 return `<div class="op-title"><h2>So sánh theo tháng</h2><div class="formrow"><input type="month" id="searchField" value="${a.Ngay.slice(0,7)}">${button('Xem','search','month')}</div></div>`+
 cards(label('Lợi nhuận ước tính',money(net(a)),true),label('Bán hàng sau hoàn',money(a.DoanhThu-a.Hoan)),label('Giá vốn',money(a.GiaVon)),label('So với tháng trước',money(net(a)-net(b))))+
 (a.Thieu||b.Thieu?`<div class="notice warn">Thiếu công thức hoặc giá vốn cho ${a.Thieu} hóa đơn trong tháng và ${b.Thieu} hóa đơn tháng trước. Lợi nhuận có thể cao hơn thực tế.</div>`:'')+
 panel('Kết quả kinh doanh',table('Khoản mục|'+a.Ngay.slice(0,7)+'|'+b.Ngay.slice(0,7),Object.entries({DoanhThu:'Doanh thu gốc',Hoan:'Hoàn tiền',GiaVon:'Giá vốn món bán',Thu:'Thu khác',Chi:'Chi phí hoạt động',NhapKho:'Nhập kho (theo dõi riêng)'}).map(([k,v])=>[v,money(a[k]),money(b[k])]).concat([['<b>Lợi nhuận ước tính</b>',money(net(a)),money(net(b))]]))+'<p class="sub">Tiền nhập kho được tính vào giá vốn khi bán. Khoản hoàn tiền ghi nhận theo ngày hoàn, không tự nhập lại nguyên liệu.</p>')+
 panel('Bán hàng theo nhân viên',table('Thu ngân|Hóa đơn|Đã giảm|Thu trước hoàn',data.people.map(r=>[esc(r.HoTen),r.SoDon,money(r.GiamGia),money(r.DoanhThu)])));
}
function qrs(){
 const local=['localhost','127.0.0.1'].includes(location.hostname);
 return (local?'<div class="notice warn no-print">Địa chỉ localhost chỉ mở được trên máy này. Khi có hosting, in lại mã từ tên miền HTTPS của quán để dùng trên điện thoại.</div>':'')+
 '<div class="op-title no-print"><p>Mở bàn trong mục Gọi món trước khi khách gửi đơn.</p>'+button('In tất cả','print')+'</div><div class="tiles">'+data.tables.map(t=>{
   const url=new URL('MenuBan.aspx',location.href);url.hash=t.Token;
   const qr=qrcode(0,'M');qr.addData(url.href);qr.make();
   return `<section class="panel qr"><small>MỘC CAFÉ · ${esc(t.TenKhuVuc)}</small><h2>${esc(t.TenBan)}</h2>${qr.createSvgTag(4,16)}<p>Quét mã để gọi món</p><div class="op-actions no-print mt-3"><a class="action" target="_blank" rel="noopener" href="${esc(url.href)}">Mở menu</a>${button('Đổi mã','rotate',t.Ban,'soft')}</div></section>`;
 }).join('')+'</div>';
}
async function refresh(){
 if(loading)return;
 loading=true;
 try{
   data=await api(tab);
   $('opTitle').textContent=names[tab];
   const tabs=['bar',...(data.cashier?['shift','reconcile']:[]),...(data.manager?['stock','profit','qr','audit']:[])];
   $('opNav').innerHTML=tabs.map(t=>`<a class="${t===tab?'on':''}" href="VanHanh.aspx?tab=${t}">${names[t]}</a>`).join('');
   $('fresh').textContent='Cập nhật '+new Date().toLocaleTimeString('vi-VN');
   const version=JSON.stringify(data);
   if(tab==='bar'&&prior&&version!==prior&&!dlg.open){
      const last=JSON.parse(prior);
      if(data.requests.length>last.requests.length||data.tickets.some(t=>t.TrangThai===0&&!last.tickets.some(x=>x.Id===t.Id&&x.CapNhat===t.CapNhat))){
        message('Có món hoặc phiếu gọi mới.',true);document.title='● Có món mới · Mộc Café';
      }
   }
   prior=version;
   body.innerHTML=({bar,shift:shifts,reconcile,stock,profit,qr:qrs,audit:()=>panel('Hoạt động gần đây',table('Thời gian|Tài khoản|Thao tác|Chi tiết',data.logs.map(r=>[date(r.Ngay),esc(r.Nguoi),esc(r.TacVu),wrap(r.ChiTiet)])),search('q','Tìm trong nhật ký'))})[tab]();
 }catch(e){message(e.message);if(!prior)body.innerHTML=empty('Chưa tải được dữ liệu.');}finally{loading=false;}
}
async function act(action,id){
 const s=currentShift;
 switch(action){
 case 'dismiss':dlg.close();return;
 case 'submit':{
    const fields={};
    for(const el of dlg.querySelectorAll('input,select,textarea')){if(!el.reportValidity())return;fields[el.name]=el.value.trim()}
    await submitDialog(fields);return;
 }
 case 'refresh':message('');await refresh();return;
 case 'print':window.print();return;
 case 'printShift':slip(id);return;
 case 'search':query.set(id,$('searchField').value);location.search=query;return;
 case 'approve':await api(action,{id});await refresh();return;
 case 'reject':form(action,'Từ chối phiếu #'+id,reason,{id},'Từ chối');return;
 case 'make':{
    const r=data.tickets.find(x=>x.Id==id);
    await api(action,{id,qty:r.SoLuong,note:r.GhiChu?.trim()||'',stage:r.TrangThai+1});await refresh();return;
 }
 case 'open':form(action,'Mở ca bán hàng',amount('Tiền mặt đầu ca (đ)',0),{},'Mở ca');return;
 case 'close':form(action,'Chốt ca #'+id,'<p>Quỹ dự kiến <b>'+money(s.PhaiCo)+'</b></p>'+amount('Tiền mặt đếm được (đ)',0)+note('Giải thích nếu có chênh lệch',true),{id},'Xác nhận chốt ca');return;
 case 'entry':form(action,'Ghi vào sổ quỹ',select('type','Loại phiếu',{Thu:'Thu khác',Chi:'Chi phí hoạt động'})+amount()+method+note()+'<p class="sub">Nhập nguyên liệu tại mục Kho để tránh ghi chi trùng.</p>');return;
 case 'cancelQR':{
    const cash=data.pending.find(r=>r.MaThamChieuThanhToan===id).TienMatGop;
    form(action,'Hủy mã thanh toán','<p>Kiểm tra tiền vào trước khi hủy mã.</p>'+(cash?'<label><input type="checkbox" required name="returned" value="yes"> Đã trả lại '+money(cash)+' tiền mặt cho khách</label>':'')+reason,{code:id},'Hủy QR');return;
 }
 case 'resolve':form(action,'Ghi kết quả đối soát','<p>Thao tác này chỉ lưu ghi chú kiểm tra. Trạng thái hóa đơn giữ nguyên.</p>'+reason,{id});return;
 case 'refund':{
   const bill=data.bills.find(b=>b.MaHoaDon===id);
   form(action,'Ghi hoàn '+money(bill.TienPhaiTra),'<p>'+esc(id)+'</p><p class="notice warn">Chỉ ghi nhận sau khi đã trả lại toàn bộ tiền cho khách qua '+payLabel(bill,bill.TienPhaiTra).toLowerCase()+'. Ứng dụng không chuyển tiền.</p>'+reason,{bill:id},'Đã hoàn đủ tiền');return;
 }
 case 'rotate':form(action,'Đổi mã QR bàn','Mã in cũ sẽ ngừng hoạt động. Sau khi đổi, hãy in mã mới.',{id},'Đổi mã');return;
 case 'item':form(action,'Thêm nguyên liệu',input('name','Tên nguyên liệu','text','maxlength="100"')+input('unit','Đơn vị (g, ml, cái…)','text','maxlength="15"')+input('min','Cảnh báo khi tồn bằng hoặc dưới','number','step="0.001" min="0"'));return;
 case 'stockin':case 'stocktake':{
    const item=data.items.find(x=>x.Id==id),buy=action==='stockin';
    form(action,(buy?'Nhập kho · ':'Kiểm kê · ')+item.Ten,'<p>Tồn hiện tại '+num(item.Ton)+' '+esc(item.DonVi)+'</p>'+
      quantity((buy?'Số lượng nhập':'Số lượng thực đếm')+' ('+item.DonVi+')',buy?'0.001':'0')+(buy?amount('Tổng tiền nhập (đ)')+method:'')+note(buy?'Nhà cung cấp / chứng từ':'Lý do điều chỉnh'),{id});return;
 }
 case 'size':{
    const size=data.sizes.find(x=>x.Co===id);
    form(action,'Size '+id,amount('Phụ thu (đ)',0)+input('factor','Hệ số nguyên liệu so với S','number','min="1" max="10" step="0.01"'),{size:id});
    dlg.querySelector('[name=amount]').value=size.PhuThu;dlg.querySelector('[name=factor]').value=size.HeSo;return;
 }
 case 'topping':{
    const t=data.tops.find(x=>x.Id==id)||{Ten:'',Gia:0,Luong:0,Bat:true};
    form(action,id?'Chỉnh topping':'Thêm topping',input('name','Tên topping','text','maxlength="50"')+amount('Phụ thu (đ)',0)+
        select('nl','Nguyên liệu',{0:'Chưa liên kết',...Object.fromEntries(data.items.map(x=>[x.Id,x.Ten+' ('+x.DonVi+')']))})+
        quantity('Định lượng mỗi phần (0 nếu chưa liên kết)','0')+select('enabled','Trạng thái',{1:'Đang bán',0:'Ngừng bán'}),{id});
    for(const [key,value] of Object.entries({name:t.Ten,amount:t.Gia,nl:t.NL||0,qty:t.Luong,enabled:+t.Bat}))dlg.querySelector('[name='+key+']').value=value;
    return;
 }
 case 'recipe':{
    if(!data.items.length)throw new Error('Thêm nguyên liệu trước khi đặt định lượng.');
    form(action,'Công thức · '+data.menu.find(x=>x.MaDoUong===id).TenDoUong,select('id','Nguyên liệu',Object.fromEntries(data.items.map(x=>[x.Id,x.Ten+' ('+x.DonVi+')'])))+
      quantity('Định lượng cho một phần','0')+'<p class="sub">Lưu từng nguyên liệu. Nhập 0 để bỏ nguyên liệu khỏi công thức.</p>',{drink:id});
    const list=dlg.querySelector('select');list.onchange=()=>{dlg.querySelector('[name=qty]').value=data.recipes.find(x=>x.Mon===id&&x.NL==list.value)?.Luong??''};list.onchange();return;
 }
 }
}
app.addEventListener('click',async e=>{
 const b=e.target.closest('[data-act]');if(!b||working)return;
 working=true;b.disabled=true;
 try{await act(b.dataset.act,b.dataset.id)}
 catch(err){if(dlg.open)$('formError').textContent=err.message;else message(err.message)}
 finally{working=false;b.disabled=false;}
});
app.addEventListener('keydown',e=>{if(e.key==='Enter'&&e.target.tagName==='INPUT'){e.preventDefault();(dlg.open?dlg.querySelector('[data-act=submit]'):app.querySelector('[data-act=search]'))?.click()}});
{
 refresh();if(tab==='bar')setInterval(()=>{if(!working&&!dlg.open&&!document.hidden)refresh()},3500);
 document.addEventListener('visibilitychange',()=>{if(!document.hidden&&!dlg.open&&tab==='bar')refresh()});
}
})();
