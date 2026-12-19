(() => {
'use strict';
const $=id=>document.getElementById(id), guest=!!$('guestSales'), pos=$('sales'), offline=!!$('offlineSales');
const dlg=$('saleDialog'), state=$('saleState'), order=pos?.dataset.order||'', token=location.hash.slice(1);
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const money=n=>Number(n).toLocaleString('vi-VN')+' đ';
const uid=()=>crypto.randomUUID?crypto.randomUUID():'10000000-1000-4000-8000-100000000000'.replace(/[018]/g,c=>(c^crypto.getRandomValues(new Uint8Array(1))[0]&15>>c/4).toString(16));
const say=t=>state.textContent=t;
const orderUrl=id=>'GoiMonThanhToan.aspx?don='+encodeURIComponent(id);
const total=cart=>cart.reduce((sum,r)=>sum+r.qty*r.price,0);
const action=(k,title,cls='')=>`<button type="button" class="${cls}" data-sale="${k}">${esc(title)}</button>`;
const selectTable=t=>`<option value="${t.MaBan}">${esc(t.TenBan)} · ${t.MaDonHang?'Đang phục vụ':'Trống'}</option>`;
const prefix='moc.sales.1.'+new URL('.',location.href).pathname+'.', cacheKey=prefix+'menu';
let data, basket=[], basketId, syncing=false, busy=false, poll, boundTable, chosen='', guestNote='';
if($('method')){
    const changed=()=>{
        const mixed=$('method').value==='KetHop';
        $('mixedPanel').hidden=!mixed;
        $('mixedPanel').querySelectorAll('input').forEach(i=>i.disabled=!mixed);
    };
    $('method').onchange=changed;changed();
}
async function api(fields){
    const options={headers:{'X-Cafe':'1'},cache:'no-store',signal:AbortSignal.timeout(15000)};
    if(fields){options.method='POST';options.body=new URLSearchParams({...fields,csrf:data?.csrf||''});}
    const r=await fetch('CafeOps.ashx'+(fields?'':'?view=sales&don='+encodeURIComponent(order)),options);
    const result=await r.json().catch(()=>null);
    if(!r.ok||!result||result.error){
        const err=new Error(result?.error||'Chưa kết nối được máy chủ. Kiểm tra đăng nhập.');
        err.status=r.status;throw err;
    }
    return result;
}
function dialog(title,html,ok,submit){
    dlg.innerHTML=`<header><h2 id="saleTitle">${esc(title)}</h2>${action('dismiss','Đóng','subtle')}</header>${html}
        <p role="alert" id="saleError"></p>${action('confirm',ok,'primary')}`;
    if(!dlg.open)dlg.showModal();
    const btn=dlg.querySelector('[data-sale=confirm]');
    btn.onclick=async()=>{
        if(busy)return;
        for(const i of dlg.querySelectorAll('input,select'))if(!i.reportValidity())return;
        busy=true;btn.disabled=true;
        try{await submit();}
        catch(e){$('saleError').textContent=e.message;}
        finally{busy=false;btn.disabled=false;}
    };
}
dlg.addEventListener('keydown',e=>{
    if(e.key==='Enter'&&e.target.tagName==='INPUT'){e.preventDefault();dlg.querySelector('[data-sale=confirm]')?.click();}
});
dlg.addEventListener('cancel',e=>{if(busy)e.preventDefault()});
function product(id){
    const m=data.menu.find(x=>x.MaDoUong===id);
    if(!m?.ConHang)return say('Món đã hết hoặc thay đổi. Hãy tải lại thực đơn.');
    if(pos && data.pending?.length)return say('Kiểm tra QR đang chờ trước khi gọi thêm món.');
    if(pos && Array.from(document.querySelectorAll('.pos-bill table input')).some(i=>i.value!==i.defaultValue))
        return say('Lưu thay đổi trong đơn trước khi thêm món.');
    const size=m.CoSize?`<fieldset><legend>Chọn size</legend><div class="sizes">${data.sizes.map(s=>
        `<label><input type="radio" name="optSize" value="${s.Co}" ${s.Co==='S'?'checked':m['Co'+s.Co]?'':'disabled'}> ${s.Co}
        <small>${s.Co!=='S'&&!m['Co'+s.Co]?'Hết':money(m.GiaBanHienTai+s.PhuThu)}</small></label>`).join('')}</div></fieldset>`:'';
    const tops=m.CoSize&&data.tops.length?`<fieldset><legend>Thêm topping</legend>${data.tops.map(t=>
        `<label class="option"><input type="checkbox" data-top="${t.Id}" ${t.ConHang?'':'disabled'}> ${esc(t.Ten)}<b>${t.ConHang?'+'+money(t.Gia):'Hết hàng'}</b></label>`).join('')}</fieldset>`:'';
    const row=()=>{
        const s=data.sizes.find(s=>s.Co===dlg.querySelector('[name=optSize]:checked')?.value)||data.sizes[0];
        const toppings=data.tops.filter(t=>dlg.querySelector('[data-top="'+t.Id+'"]:checked'));
        return {mon:id,size:s.Co,tops:toppings.map(t=>t.Id),qty:Number($('saleQty').value),
            price:m.GiaBanHienTai+s.PhuThu+toppings.reduce((n,t)=>n+t.Gia,0),
            name:m.TenDoUong+(m.CoSize?' · '+s.Co:'')+toppings.map(t=>' + '+t.Ten).join('')};
    };
    const request=uid();
    dialog(m.TenDoUong,size+tops+`<label class="option">Số lượng<input type="number" id="saleQty" min="1" max="${guest?30:99}" value="1" required></label>`+
        (pos?'<label>Ghi chú món<input type="text" maxlength="200" id="saleNote" placeholder="Ít đá, ít đường…"></label>':''),
        'Thêm món',async()=>{
            const r=row();
            if(r.tops.length>6)throw Error('Chọn tối đa 6 topping.');
            if(pos){
                if(!boundTable)throw Error('Mở bàn hoặc về đơn gốc để thêm món.');
                await sendStaff(boundTable,[r],$('saleNote').value,request);
            }else{
                if(basket.length>=40)throw Error('Mỗi phiếu tối đa 40 dòng món.');
                if(!basket.length)basketId=uid();
                basket.push(r);paintBasket();
            }
            dlg.close();
        });
    const price=()=>{const r=row();dlg.querySelector('[data-sale=confirm]').textContent=(pos?'Thêm vào đơn':'Thêm vào giỏ')+' · '+money(r.qty*r.price);};
    dlg.oninput=price;price();
}
function setDialog(title,html,text,callback){
    dlg.oninput=null;dialog(title,html,text,callback);
}
function move(kind){
    const labels={split:'Tách bàn',share:'Chia hóa đơn',merge:'Gộp bàn',undo:'Nhập lại đơn gốc'};
    const selecting=['split','share'].includes(kind);
    const targets=data.tables.filter(t=>t.MaDonHang!==order && (kind==='merge'?!!t.MaDonHang:!t.MaDonHang));
    const needsTable=['split','merge'].includes(kind);
    if(needsTable&&!targets.length)return say(kind==='merge'?'Không còn bàn khác đang phục vụ.':'Không còn bàn trống.');
    const destination=needsTable?`<label>Bàn đích<select id="destination" required><option value="">Chọn bàn</option>${targets.map(selectTable).join('')}</select></label>`:'';
    const chooser=selecting?'<p>Nhập số phần cần tách. Giữ lại ít nhất một món trên bàn gốc.</p>'+data.lines.map((r,i)=>
        `<label class="option"><span>${esc(r.Ten)} × ${r.SoLuong}<small>${esc(r.GhiChuMon)} · ${money(r.Gia)}/phần</small></span>
        <input type="number" id="part${i}" value="0" min="0" max="${r.SoLuong}" required></label>`).join(''):'<p>'+(kind==='merge'?'Toàn bộ món sẽ chuyển sang bàn đích. Bàn này sẽ trống.':'Toàn bộ món của phần này sẽ được đưa về đơn gốc.')+'</p>';
    const parts=()=>selecting?data.lines.map((r,i)=>({id:r.DongId,oldQty:r.SoLuong,qty:Number($('part'+i).value)})).filter(x=>x.qty>0):[];
    setDialog(labels[kind],destination+chooser,labels[kind],async()=>{
        const dest=targets.find(x=>String(x.MaBan)===$('destination')?.value);
        const other=kind==='undo'?data.shares.find(s=>s.MaDonHang===order).DonGoc:dest?.MaDonHang||'';
        if(selecting&&!parts().length)throw Error('Chọn số lượng cần tách.');
        const r=await api({action:'move',kind,order,other,table:dest?.MaBan||0,lines:JSON.stringify(parts())});
        location.assign(orderUrl(r.order));
    });
    if(selecting)dlg.oninput=()=>{dlg.querySelector('[data-sale=confirm]').textContent=labels[kind]+' · '+money(parts().reduce((n,x)=>n+x.qty*data.lines.find(r=>r.DongId===x.id).Gia,0));};
}
function tools(){
    boundTable=data.tables.find(t=>t.MaDonHang===order);
    const child=data.shares.find(r=>r.MaDonHang===order);
    const pending=data.pending?.[0],notice=$('salePending');
    notice.hidden=!pending;
    if(pending)notice.innerHTML=(pending.TienMatGop?'Đã giữ '+money(pending.TienMatGop)+' tiền mặt. Không thu lại. ':'')+
        (pending.QuaHan?'QR đã hết hạn. ':'Đang chờ '+money(pending.TienPhaiTra)+' qua QR. ')+
        '<a href="VanHanh.aspx?tab=shift">Kiểm tra trong Ca bán</a>';

    const btn=(a,t)=>action(a,t,'btn btn-sm btn-outline-primary');
    $('saleActions').innerHTML=child?`<a href="${orderUrl(child.DonGoc)}">← Đơn gốc</a> ${btn('undo','Nhập lại đơn gốc')}`:
        boundTable?(data.lines.length?btn('share','Chia hóa đơn')+btn('split','Tách bàn')+btn('merge','Gộp bàn'):'')+
        data.shares.filter(s=>s.DonGoc===order).map((s,i)=>`<a class="btn btn-sm btn-primary" href="${orderUrl(s.MaDonHang)}">Phần ${i+1} · ${money(s.Tong)}</a>`).join(''):'';
    for(const b of document.querySelectorAll('[data-product]')){
        const m=data.menu.find(m=>m.MaDoUong===b.dataset.product);
        b.disabled=!m?.ConHang||!boundTable;
        b.querySelector('.pos-add-btn').textContent=child?'Thêm ở đơn gốc':m?.ConHang?'+ Thêm':'Hết nguyên liệu';
    }
}
function renderMenu(){
    if(guest){
        const t=data.tables[0];
        $('guestTitle').textContent=t.TenBan;
        say(t.MaDonHang?'Chọn món và gửi yêu cầu đến quầy.':'Nhờ nhân viên mở bàn để gửi món.');
    }
    const options=offline?`<label>Chọn bàn<select id="offlineTable"><option value="">Chọn bàn phục vụ</option>${data.tables.map(selectTable).join('')}</select></label>`:'';
    $('saleBody').innerHTML=options+[...new Set(data.menu.map(m=>m.TenDanhMuc))].map(category=>
        `<h2>${esc(category)}</h2>`+data.menu.filter(m=>m.TenDanhMuc===category).map(m=>{
            const img=m.HinhAnh?'Hinhanh/'+encodeURIComponent(m.HinhAnh.split(/[\\/]/).pop()):'Content/moc-logo-v2.svg';
            return `<button type="button" class="menu-row" data-product="${esc(m.MaDoUong)}" ${m.ConHang?'':'disabled'}>
                ${guest?`<img width="60" height="60" loading="lazy" alt="" src="${esc(img)}">`:''}
                <span>${esc(m.TenDoUong)}<small>${money(m.GiaBanHienTai)}</small></span><b>${m.ConHang?'+ Thêm':'Hết hàng'}</b></button>`;
        }).join('')).join('')+'<div id="basket"></div>';
    if(offline){
        $('offlineTable').value=chosen;
        $('offlineTable').onchange=()=>{chosen=$('offlineTable').value;boundTable=data.tables.find(t=>String(t.MaBan)===chosen);};
        $('offlineTable').onchange();
    }
    paintBasket();
}

function paintBasket(){
    $('basket').innerHTML=basket.length?action('cart','Xem giỏ · '+basket.reduce((n,r)=>n+r.qty,0)+' phần · '+money(total(basket)),'primary'):'';
    if(offline)$('offlineTable').disabled=!!basket.length;
}
function showBasket(){
    const lines=basket.map((r,i)=>`<div class="option"><span>${esc(r.qty+' × '+r.name)}<small>${money(r.qty*r.price)}</small></span>${action('remove'+i,'Bỏ','subtle')}</div>`).join('');
    setDialog(guest?data.tables[0].TenBan:boundTable.TenBan,lines+`<label>Ghi chú chung<input type="text" id="saleNote" maxlength="200" value="${esc(guestNote)}"></label>`,
        (guest?'Gửi món':'Lưu và đồng bộ')+' · '+money(total(basket)),async()=>{
            const note=$('saleNote').value;
            if(guest){
                const id=data.tables[0].MaDonHang;
                if(!id)throw Error('Vui lòng nhờ nhân viên mở bàn.');
                await api({action:'order',token,request:basketId,order:id,items:wire(basket),note});
                say('Đã gửi món. Đang chờ nhân viên xác nhận.');
                track(basketId);
            }else await sendStaff(boundTable,basket,note,basketId);
            basket=[];guestNote='';paintBasket();dlg.close();
        });
    $('saleNote').oninput=e=>guestNote=e.target.value;
}
function track(request){
    clearInterval(poll);
    poll=setInterval(async()=>{
        try{
            const {rows}=await api({action:'track',token,request});
            const status=rows[0]?.TrangThai;
            if(status!==0){
                clearInterval(poll);
                say(status===1?'Quầy đã nhận món của bạn. Cảm ơn bạn!':status===2?'Quầy đã từ chối phiếu. Vui lòng liên hệ nhân viên.':'Bàn đã thay đổi. Hãy quét lại mã.');
            }
        }catch{say('Đang thử kết nối lại để kiểm tra phiếu…');}
    },4000);
}
const wire=rows=>JSON.stringify(rows.map(({mon,size,tops,price,qty})=>({mon,size,tops,price,qty})));
const keyFor=id=>prefix+'order.'+id;
const read=key=>JSON.parse(localStorage.getItem(key)||'null');
const save=(key,obj)=>localStorage.setItem(key,JSON.stringify(obj));
const queued=()=>Object.keys(localStorage).filter(k=>k.startsWith(prefix+'order.')).map(read)
    .filter(r=>r?.me===data.me).sort((a,b)=>a.time-b.time);
function queueView(){
    const q=queued();
    if(pos){
        if(q.length)say(q.length+' đơn tạm · Mở “Bán khi mất mạng” để kiểm tra.');
        return;
    }
    $('saleQueue').innerHTML=`<h2>Đơn chờ đồng bộ (${q.length})</h2>`+q.map(r=>
        `<article><b>${esc(r.label)} · ${money(r.sum)}</b><small>${new Date(r.time).toLocaleString('vi-VN')}</small>
        <p>${esc(r.description)} · ${esc(r.note)}</p>${r.error?`<p class="problem">${esc(r.error)}</p>`:''}
        ${action('retry'+r.request,'Thử lại','subtle')} ${action('discard'+r.request,'Bỏ bản tạm','subtle')}</article>`).join('');
}
async function sendStaff(table,rows,note,request){
    if(!table)throw Error('Hãy chọn bàn trước.');
    const previous=queued().find(r=>r.table===table.MaBan);
    const r={action:'cart',me:data.me,request,table:table.MaBan,order:table.MaDonHang||'',version:table.PhienBan,
        items:wire(rows),note,label:table.TenBan,description:rows.map(x=>x.qty+' × '+x.name).join(', '),sum:total(rows),time:Date.now()};
    // Only chain orders captured against the same still-empty table snapshot.
    if(previous&&!r.order&&previous.version===r.version)r.after=previous.after||previous.request;
    if(!offline&&!previous&&navigator.onLine){
        try{const response=await api(r);location.assign(orderUrl(response.order));return;}
        catch(e){if(e.status)throw e;}
    }
    save(keyFor(request),r);
    say('Đã lưu tạm trên máy. Chưa xác nhận bán hàng.');
    queueView();
    if(navigator.onLine)setTimeout(sync,100);
}
let lastSync=0;
async function sync(){
    if(syncing||busy||guest||!navigator.onLine)return;
    syncing=true;
    try{
        const fresh=await api();
        if(offline && !lastSync && !basket.length && data?.me!==fresh.me)data=fresh;
        if(data && data.me!==fresh.me){
            say('Nhân viên đã thay đổi. Tải lại trang và đăng nhập đúng tài khoản để đồng bộ.');return;
        }
        data=fresh;
        const {me,menu,sizes,tops,tables}=data;
        save(cacheKey,{me,menu,sizes,tops,tables,saved:Date.now()});
        if(pos)tools();
        let sent=0;
        for(const row of queued()){
            if(row.error||!read(keyFor(row.request)))continue;
            const r=read(keyFor(row.request));
            if(r.after)continue;
            try{
                const res=await api(r);
                for(const child of queued().filter(c=>c.after===r.request)){
                    child.order=res.order;delete child.after;save(keyFor(child.request),child);
                }
                localStorage.removeItem(keyFor(r.request));sent++;
            }catch(e){
                if(![400,409].includes(e.status))throw e;
                r.error=e.message;save(keyFor(r.request),r);
            }
        }
        if(sent&&pos && !dlg.open && !Array.from(document.querySelectorAll('.pos-bill input')).some(i=>i.value!==i.defaultValue)){
            location.reload();return;
        }
        if(sent&&offline){
            data=await api();
            save(cacheKey,{me,menu,sizes,tops,tables:data.tables,saved:Date.now()});
        }
        if(offline&&!basket.length&&!dlg.open)renderMenu();
        say(sent?'Đã đồng bộ '+sent+' đơn.':offline?'Đang kết nối · '+data.me:'');
        queueView();lastSync=Date.now();
    }catch(e){
        if(offline&&data&&!$('offlineTable')&&!e.status){renderMenu();queueView();}
        say(e.status?e.message+' Đăng nhập lại tại quầy để đồng bộ.':'Chưa kết nối được. Đơn đã lưu vẫn nằm trên máy.');
    }finally{syncing=false;}
}
document.addEventListener('click',async e=>{
    const b=e.target.closest('[data-sale],[data-product]');if(!b||busy)return;
    const k=b.dataset.sale||'';
    try{
        if(k==='dismiss')return dlg.close();
        if(!data)return say('Chưa tải xong thực đơn. Vui lòng kiểm tra kết nối.');
        if(b.dataset.product){
            if(offline&&!boundTable){$('offlineTable').focus();return say('Chọn bàn trước khi thêm món.');}
            return product(b.dataset.product);
        }
        if(['merge','split','share','undo'].includes(k)){
            if(!navigator.onLine)return say('Cần có mạng để chuyển món giữa các đơn.');
            if(Array.from(document.querySelectorAll('.pos-bill table input')).some(i=>i.value!==i.defaultValue))
                return say('Lưu thay đổi trong đơn trước khi chuyển món.');
            if(queued().length)return say('Đồng bộ đơn tạm trước khi chuyển món.');
            return move(k);
        }
        if(k==='cart')return showBasket();
        if(k.startsWith('remove')){
            basket.splice(Number(k.slice(6)),1);basketId=uid();paintBasket();
            if(basket.length)showBasket();else dlg.close();
        }
        if(k.startsWith('retry')||k.startsWith('discard')){
            if(syncing)return say('Đang đồng bộ. Vui lòng chờ.');
            const row=queued().find(r=>k.endsWith(r.request));if(!row)return;
            if(k.startsWith('retry')){
                if(row.after)return say('Đơn mở bàn cần được đồng bộ trước.');
                delete row.error;save(keyFor(row.request),row);queueView();await sync();
            }else if(confirm('Chỉ bỏ bản tạm trên máy này. Kiểm tra đơn trên máy chủ trước khi bỏ.')){
                for(const child of queued().filter(c=>c.after===row.request)){
                    delete child.after;child.error='Đơn mở bàn đã bị bỏ. Kiểm tra bàn trước khi thử lại.';save(keyFor(child.request),child);
                }
                localStorage.removeItem(keyFor(row.request));queueView();
            }
        }
    }catch(err){say(err.message);}
});
async function init(){
    if(guest){data=await api({action:'menu',token});renderMenu();return;}
    if('serviceWorker' in navigator)navigator.serviceWorker.register('cafe-sw.js').catch(()=>say('Chưa thể lưu màn hình ngoại tuyến. Kiểm tra HTTPS.'));
    if(offline){
        data=read(cacheKey);
        if(data&&!navigator.onLine){renderMenu();queueView();say('Thực đơn lưu lúc '+new Date(data.saved).toLocaleString('vi-VN')+' · '+data.me);}
        else say('Cần mở quầy khi có mạng lần đầu để lưu thực đơn.');

    }
    await sync();
    window.addEventListener('online',sync);
    window.addEventListener('offline',()=>say('Mất mạng · Chỉ lưu đơn tạm trên máy.'));
    window.addEventListener('storage',e=>{if(data&&e.key?.startsWith(prefix+'order.'))queueView();});
    setInterval(()=>{if(!document.hidden&&!dlg.open&&(!data||queued().some(r=>!r.error)||Date.now()-lastSync>45000))sync();},6000);
}
init().catch(e=>say(e.message));
})();
