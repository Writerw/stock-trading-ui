// Cloudflare Pages advanced-mode worker.
// Serves the static Flutter site AND a small /api backed by KV (binding: KV).
// Public: GET /api/config, GET /api/validate?key=...
// Admin (header x-admin-pin): POST /api/skip, GET/POST/DELETE /api/keys, POST /api/keys-active

const PIN = '0099';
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

async function api(request, env, url) {
  const kv = env.KV;
  const path = url.pathname.replace(/^\/api\//, '').replace(/\/$/, '');
  const method = request.method;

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

  // ---- admin (PIN required) ----
  if (request.headers.get('x-admin-pin') !== PIN) return json({ error: 'unauthorized' }, 401);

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
    return env.ASSETS.fetch(request);
  },
};
