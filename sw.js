const CACHE='elantra-media-v03';
const FILES=['./','./index.html','./style.css?v=03','./app.js?v=03','./manifest.webmanifest','./icon-192.png','./icon-512.png'];
self.addEventListener('install',e=>e.waitUntil(caches.open(CACHE).then(c=>c.addAll(FILES)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(keys=>Promise.all(keys.filter(k=>k.startsWith('elantra-media-')&&k!==CACHE).map(k=>caches.delete(k)))).then(()=>self.clients.claim())));
self.addEventListener('fetch',e=>{
  if(e.request.method!=='GET'||!e.request.url.startsWith(self.registration.scope))return;
  const known=FILES.map(p=>new URL(p,self.registration.scope).href);
  if(!known.includes(e.request.url)&&e.request.mode!=='navigate')return;
  e.respondWith(fetch(e.request).then(r=>{
    if(r.ok){const copy=r.clone();e.waitUntil(caches.open(CACHE).then(c=>c.put(e.request,copy)));}
    return r;
  }).catch(async()=>await caches.match(e.request)|| (e.request.mode==='navigate'?await caches.match(new URL('./',self.registration.scope).href):null)||Response.error()));
});
