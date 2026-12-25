const tabs = [...document.querySelectorAll('.tab')];
const panels = [...document.querySelectorAll('.panel')];
function showTab(name){
  tabs.forEach(t=>t.classList.toggle('active',t.dataset.tab===name));
  panels.forEach(p=>p.classList.toggle('active',p.id===name));
}
tabs.forEach(t=>t.addEventListener('click',()=>showTab(t.dataset.tab)));
document.getElementById('carMode').addEventListener('click',()=>showTab('car'));
document.querySelectorAll('[data-go]').forEach(b=>b.addEventListener('click',()=>showTab(b.dataset.go)));

const frame=document.getElementById('browserFrame');
const urlInput=document.getElementById('urlInput');
let historyList=['https://www.google.com'], historyIndex=0;
function normalizeAddress(raw){
  let value=raw.trim();
  if(!value) return null;
  if(!/^https?:\/\//i.test(value)) value='https://'+value;
  try { const u=new URL(value); if(!['http:','https:'].includes(u.protocol)) return null; return u.href; }
  catch { return null; }
}
function navigate(url,add=true){
  const safe=normalizeAddress(url); if(!safe){alert('Проверь адрес сайта');return;}
  frame.src=safe; urlInput.value=safe;
  if(add){historyList=historyList.slice(0,historyIndex+1);historyList.push(safe);historyIndex++;}
}
document.getElementById('addressForm').addEventListener('submit',e=>{e.preventDefault();navigate(urlInput.value)});
document.getElementById('backBtn').addEventListener('click',()=>{if(historyIndex>0){historyIndex--;navigate(historyList[historyIndex],false)}});
document.getElementById('forwardBtn').addEventListener('click',()=>{if(historyIndex<historyList.length-1){historyIndex++;navigate(historyList[historyIndex],false)}});
document.getElementById('reloadBtn').addEventListener('click',()=>{frame.src=frame.src});
document.getElementById('externalBtn').addEventListener('click',()=>{const u=normalizeAddress(urlInput.value);if(u)window.open(u,'_blank','noopener')});

function youtubeId(raw){
  const s=raw.trim();
  if(/^[A-Za-z0-9_-]{11}$/.test(s)) return s;
  try{
    const u=new URL(s);
    if(u.hostname==='youtu.be'){const id=u.pathname.slice(1).split('/')[0];return /^[A-Za-z0-9_-]{11}$/.test(id)?id:null;}
    if(['youtube.com','www.youtube.com','m.youtube.com'].includes(u.hostname)){
      const id=u.searchParams.get('v');if(id && /^[A-Za-z0-9_-]{11}$/.test(id)) return id;
      const m=u.pathname.match(/\/(?:embed|shorts)\/([A-Za-z0-9_-]{11})/); if(m) return m[1];
    }
  }catch{}
  return null;
}
function loadYoutube(raw){
  const id=youtubeId(raw);
  if(!id){alert('Вставь корректную ссылку YouTube или ID видео');return;}
  document.getElementById('youtubeFrame').src='https://www.youtube-nocookie.com/embed/'+id;
  document.getElementById('youtubeInput').value=raw;
  document.getElementById('youtubeOpen').dataset.url='https://www.youtube.com/watch?v='+id;
}
document.getElementById('youtubeForm').addEventListener('submit',e=>{e.preventDefault();loadYoutube(document.getElementById('youtubeInput').value)});
document.getElementById('youtubeOpen').addEventListener('click',()=>window.open(document.getElementById('youtubeOpen').dataset.url||'https://www.youtube.com','_blank','noopener'));
if('serviceWorker' in navigator) window.addEventListener('load',()=>navigator.serviceWorker.register('./sw.js').catch(()=>{}));
