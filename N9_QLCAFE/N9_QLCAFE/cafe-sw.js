// Only the public static ordering shell belongs in Cache Storage.
const namePrefix='moc-offline-'+self.registration.scope+'-';
const cacheName=namePrefix+'1';
const url=p=>new URL(p,self.registration.scope).href;
const assets=['BanOffline.html','Content/cafe-sales.css?v=1','Scripts/cafe-sales.js?v=1','Content/moc-logo-v2.svg'].map(url);
self.addEventListener('install',event=>event.waitUntil((async()=>{
  const cache=await caches.open(cacheName);
  await cache.addAll(assets.map(u=>new Request(u,{cache:'reload'})));
  await self.skipWaiting();
})()));
self.addEventListener('activate',event=>event.waitUntil((async()=>{
  for(const k of await caches.keys()) if(k.startsWith(namePrefix)&&k!==cacheName)await caches.delete(k);
  await self.clients.claim();
})()));
self.addEventListener('fetch',event=>{
  const r=event.request;
  if(r.method!=='GET')return;
  if(assets.includes(r.url))event.respondWith(caches.open(cacheName).then(async c=>(await c.match(r))||fetch(r)));
  else if(r.mode==='navigate' && new URL(r.url).pathname===new URL(url('GoiMonThanhToan.aspx')).pathname)
    event.respondWith(fetch(r).catch(()=>caches.open(cacheName).then(c=>c.match(assets[0]))));
});
