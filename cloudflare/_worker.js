// Cloudflare Pages advanced-mode worker.
// Serves the static Flutter site, a small /api backed by KV (binding: KV),
// and a hidden server-rendered admin panel at a secret path.
// Public: GET /api/config, GET /api/validate?key=...
// Admin (header x-admin-pin): POST /api/skip, GET/POST/DELETE /api/keys, POST /api/keys-active
// The admin PIN and the secret panel path live ONLY here (server), never in the app.

const PIN = '009999';
const ADMIN_PATH = 'panel-ci81aemxdf'; // secret URL: /panel-ci81aemxdf
const LOCK_MAX = 5; // wrong tries before lockout
const LOCK_WINDOW = 15 * 60; // seconds

const CORS = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': '*',
  'access-control-allow-methods': 'GET,POST,DELETE,OPTIONS',
};
const json = (o, s = 200) =>
  new Response(JSON.stringify(o), {
    status: s,
    headers: { 'content-type': 'application/json', ...CORS },
  });

// ---- brute-force lockout, keyed by caller IP ----
async function lockState(kv, ip) {
  const rec = await kv.get('lock:' + ip, 'json');
  if (!rec) return { fails: 0, locked: false };
  const now = Date.now() / 1000;
  if (rec.until && now < rec.until) return { fails: rec.fails, locked: true, left: Math.ceil(rec.until - now) };
  return { fails: rec.fails || 0, locked: false };
}
async function noteFail(kv, ip) {
  const st = await lockState(kv, ip);
  const fails = (st.fails || 0) + 1;
  const rec = { fails };
  if (fails >= LOCK_MAX) rec.until = Date.now() / 1000 + LOCK_WINDOW;
  await kv.put('lock:' + ip, JSON.stringify(rec), { expirationTtl: LOCK_WINDOW });
}
async function clearFail(kv, ip) {
  await kv.delete('lock:' + ip);
}

async function api(request, env, url) {
  const kv = env.KV;
  const path = url.pathname.replace(/^\/api\//, '').replace(/\/$/, '');
  const method = request.method;
  const ip = request.headers.get('cf-connecting-ip') || 'anon';

  if (method === 'OPTIONS') return new Response(null, { status: 204, headers: CORS });
  if (!kv) return json({ error: 'kv_unbound' }, 500);

  // ---- public reads ----
  if (path === 'config' && method === 'GET') {
    const c = await kv.get('config', 'json');
    return json({ skip: !!(c && c.skip) });
  }
  if (path === 'validate' && method === 'GET') {
    const key = url.searchParams.get('key') || '';
    const rec = await kv.get('key:' + key, 'json');
    let valid = false;
    if (rec && rec.active !== false) {
      if (!rec.expires_at || new Date(rec.expires_at) >= new Date()) valid = true;
    }
    return json({ valid });
  }

  // ---- admin (PIN required, with lockout) ----
  const st = await lockState(kv, ip);
  if (st.locked) return json({ error: 'locked', retry_after: st.left }, 429);
  if (request.headers.get('x-admin-pin') !== PIN) {
    await noteFail(kv, ip);
    const after = await lockState(kv, ip);
    return json({ error: 'unauthorized', tries_left: Math.max(0, LOCK_MAX - after.fails) }, 401);
  }
  await clearFail(kv, ip); // correct PIN resets the counter

  if (path === 'skip' && method === 'POST') {
    const b = await request.json();
    await kv.put('config', JSON.stringify({ skip: !!b.skip }));
    return json({ ok: true });
  }
  if (path === 'keys' && method === 'GET') {
    const list = await kv.list({ prefix: 'key:' });
    const out = [];
    for (const k of list.keys) {
      const v = await kv.get(k.name, 'json');
      if (v) out.push({ key: k.name.slice(4), ...v });
    }
    out.sort((a, b) => (b.created_at || '').localeCompare(a.created_at || ''));
    return json({ keys: out });
  }
  if (path === 'keys' && method === 'POST') {
    const b = await request.json();
    if (!b.key) return json({ error: 'no_key' }, 400);
    await kv.put(
      'key:' + b.key,
      JSON.stringify({
        name: b.name || '',
        note: b.note || '',
        expires_at: b.expires_at || null,
        active: true,
        created_at: new Date().toISOString(),
      })
    );
    return json({ ok: true });
  }
  if (path === 'keys' && method === 'DELETE') {
    const key = url.searchParams.get('key') || '';
    await kv.delete('key:' + key);
    return json({ ok: true });
  }
  if (path === 'keys-active' && method === 'POST') {
    const b = await request.json();
    const v = await kv.get('key:' + b.key, 'json');
    if (v) {
      v.active = !!b.active;
      await kv.put('key:' + b.key, JSON.stringify(v));
    }
    return json({ ok: true });
  }
  return json({ error: 'not_found', path }, 404);
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname.startsWith('/api/')) return api(request, env, url);
    const clean = url.pathname.replace(/^\//, '').replace(/\/$/, '');
    if (clean === ADMIN_PATH) {
      return new Response(ADMIN_HTML, {
        headers: { 'content-type': 'text/html; charset=utf-8', 'x-robots-tag': 'noindex, nofollow' },
      });
    }
    return env.ASSETS.fetch(request);
  },
};

// ---- hidden admin page (served only at the secret path) ----
const ADMIN_HTML = `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<meta name="color-scheme" content="light">
<meta name="robots" content="noindex, nofollow">
<title>Panel</title>
<style>
  :root{color-scheme:light;}
  *{box-sizing:border-box;font-family:-apple-system,Segoe UI,Roboto,Inter,sans-serif;}
  body{margin:0;background:#F4F5F7;color:#1A1A2E;}
  .wrap{max-width:720px;margin:0 auto;padding:20px 16px 60px;}
  h1{font-size:20px;margin:8px 0 18px;}
  .card{background:#fff;border:1px solid #E3E6EC;border-radius:12px;padding:18px;margin-bottom:16px;}
  label{display:block;font-size:13px;color:#4A4A63;margin:10px 0 4px;}
  input{width:100%;padding:12px;border:1px solid #CDD2DC;border-radius:8px;font-size:15px;color:#1A1A2E;background:#fff;}
  input::placeholder{color:#8A90A0;}
  button{cursor:pointer;border:0;border-radius:8px;padding:12px 16px;font-size:15px;font-weight:600;}
  .primary{background:#2163F3;color:#fff;width:100%;margin-top:14px;}
  .mini{padding:7px 10px;font-size:13px;}
  .row{display:flex;align-items:center;gap:8px;flex-wrap:wrap;}
  .keyrow{border-top:1px solid #EEF0F4;padding:12px 0;}
  .kcode{font-family:ui-monospace,Menlo,monospace;font-size:15px;font-weight:700;color:#1A1A2E;}
  .muted{color:#4A4A63;font-size:13px;}
  .pill{font-size:11px;font-weight:700;padding:2px 8px;border-radius:20px;}
  .on{background:#E4F6EA;color:#137A3B;}
  .off{background:#FCE8E8;color:#B3261E;}
  .exp{background:#FBEFD6;color:#8A5A00;}
  .err{color:#B3261E;font-size:13px;margin-top:10px;min-height:16px;}
  .hide{display:none;}
  .sw{display:flex;align-items:center;justify-content:space-between;}
  .tag{display:inline-block;background:#EEF1FB;color:#2163F3;border-radius:6px;padding:4px 8px;font-size:12px;font-weight:600;}
</style>
</head>
<body>
<div class="wrap">
  <h1>Access panel</h1>

  <div id="gate" class="card">
    <label>Enter PIN</label>
    <input id="pin" type="password" inputmode="numeric" placeholder="••••••" autocomplete="off">
    <button class="primary" onclick="login()">Unlock</button>
    <div id="gateErr" class="err"></div>
  </div>

  <div id="panel" class="hide">
    <div class="card sw">
      <div><b>Skip access key</b><div class="muted">Dev only — lets anyone in with no key.</div></div>
      <button id="skipBtn" class="mini" onclick="toggleSkip()">…</button>
    </div>

    <div class="card">
      <b>Generate access key</b>
      <label>Name (who is it for)</label>
      <input id="nName" placeholder="e.g. Rahul">
      <label>Note (optional)</label>
      <input id="nNote" placeholder="e.g. trial user">
      <label>Expiry date (optional)</label>
      <input id="nExp" type="date">
      <button class="primary" onclick="genKey()">Create key</button>
      <div id="genErr" class="err"></div>
    </div>

    <div class="card">
      <div class="row" style="justify-content:space-between;">
        <b>Keys</b><button class="mini" onclick="loadKeys()" style="background:#EEF1FB;color:#2163F3;">Refresh</button>
      </div>
      <div id="keys"></div>
    </div>
  </div>
</div>

<script>
let PIN = '';
const H = () => ({'content-type':'application/json','x-admin-pin':PIN});
function rid(){const c='ABCDEFGHJKLMNPQRSTUVWXYZ23456789';let s='';for(let i=0;i<8;i++)s+=c[Math.floor(Math.random()*c.length)];return 'SK-'+s.slice(0,4)+'-'+s.slice(4);}

async function login(){
  PIN = document.getElementById('pin').value.trim();
  const e = document.getElementById('gateErr'); e.textContent='';
  const r = await fetch('/api/keys',{headers:H()});
  if(r.status===200){document.getElementById('gate').classList.add('hide');document.getElementById('panel').classList.remove('hide');await loadSkip();await loadKeys();return;}
  if(r.status===429){const j=await r.json();e.textContent='Too many wrong tries. Wait '+Math.ceil((j.retry_after||900)/60)+' min.';return;}
  const j=await r.json().catch(()=>({})); PIN='';
  e.textContent='Wrong PIN'+(j.tries_left!=null?(' — '+j.tries_left+' tries left'):'');
}
async function loadSkip(){
  const r=await fetch('/api/config');const j=await r.json();
  const b=document.getElementById('skipBtn');
  b.textContent=j.skip?'ON':'OFF';
  b.style.background=j.skip?'#FCE8E8':'#E4F6EA';
  b.style.color=j.skip?'#B3261E':'#137A3B';
  b.dataset.v=j.skip?'1':'0';
}
async function toggleSkip(){
  const b=document.getElementById('skipBtn');const next=b.dataset.v!=='1';
  await fetch('/api/skip',{method:'POST',headers:H(),body:JSON.stringify({skip:next})});
  await loadSkip();
}
async function genKey(){
  const e=document.getElementById('genErr');e.textContent='';
  const key=rid();
  const exp=document.getElementById('nExp').value;
  const body={key,name:document.getElementById('nName').value,note:document.getElementById('nNote').value,expires_at:exp?new Date(exp+'T23:59:59').toISOString():null};
  const r=await fetch('/api/keys',{method:'POST',headers:H(),body:JSON.stringify(body)});
  if(r.status===200){document.getElementById('nName').value='';document.getElementById('nNote').value='';document.getElementById('nExp').value='';await loadKeys();}
  else e.textContent='Failed to create';
}
async function loadKeys(){
  const r=await fetch('/api/keys',{headers:H()});const j=await r.json();
  const box=document.getElementById('keys');box.innerHTML='';
  (j.keys||[]).forEach(k=>{
    const expd=k.expires_at&&new Date(k.expires_at)<new Date();
    const d=document.createElement('div');d.className='keyrow';
    const pill=k.active===false?'<span class="pill off">disabled</span>':(expd?'<span class="pill exp">expired</span>':'<span class="pill on">active</span>');
    d.innerHTML='<div class="row" style="justify-content:space-between;"><span class="kcode">'+k.key+'</span>'+pill+'</div>'+
      '<div class="muted">'+(k.name||'—')+(k.note?(' · '+k.note):'')+(k.expires_at?(' · exp '+new Date(k.expires_at).toLocaleDateString()):' · no expiry')+'</div>'+
      '<div class="row" style="margin-top:8px;">'+
      '<button class="mini" style="background:#EEF1FB;color:#2163F3;" onclick="cpy(\\''+k.key+'\\')">Copy</button>'+
      '<button class="mini" style="background:#F2F3F6;color:#1A1A2E;" onclick="tog(\\''+k.key+'\\','+(k.active===false)+')">'+(k.active===false?'Enable':'Disable')+'</button>'+
      '<button class="mini" style="background:#FCE8E8;color:#B3261E;" onclick="del(\\''+k.key+'\\')">Delete</button>'+
      '</div>';
    box.appendChild(d);
  });
  if(!(j.keys||[]).length)box.innerHTML='<div class="muted" style="padding-top:12px;">No keys yet.</div>';
}
function cpy(k){navigator.clipboard&&navigator.clipboard.writeText(k);}
async function tog(k,makeActive){await fetch('/api/keys-active',{method:'POST',headers:H(),body:JSON.stringify({key:k,active:makeActive})});await loadKeys();}
async function del(k){if(!confirm('Delete '+k+'?'))return;await fetch('/api/keys?key='+encodeURIComponent(k),{method:'DELETE',headers:H()});await loadKeys();}
document.getElementById('pin').addEventListener('keydown',e=>{if(e.key==='Enter')login();});
</script>
</body>
</html>`;
