// GW OTT India API - koi npm package nahi chahiye (Node 18+)
const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const PORT = process.env.PORT || 4000;
const KEY = process.env.ADMIN_API_KEY;
const DB = process.env.DB_FILE || path.join(__dirname, 'media.json');
if (!KEY) { console.error('ADMIN_API_KEY set karein'); process.exit(1); }

const RATINGS = ['U', 'U/A 7+', 'U/A 13+', 'U/A 16+'];
const CATEGORIES = ['new_movie', 'old_movie', 'new_song', 'old_song', 'series', 'anime', 'cartoon'];

const load = () => (fs.existsSync(DB) ? JSON.parse(fs.readFileSync(DB, 'utf8')) : []);
const save = (items) => {
  fs.writeFileSync(DB + '.tmp', JSON.stringify(items, null, 2));
  fs.renameSync(DB + '.tmp', DB);
};
const send = (res, code, body, type = 'application/json') => {
  res.writeHead(code, {
    'Content-Type': type + '; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Content-Type, x-admin-key',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  });
  res.end(type === 'application/json' ? JSON.stringify(body) : body);
};
const hash = (s) => crypto.createHash('sha256').update(String(s)).digest();

function validate(m) {
  if (!m || typeof m !== 'object') return 'JSON object chahiye';
  if (!/^[\w-]{1,64}$/.test(m.id || '')) return 'id: sirf letters, digits, _ -';
  if (!CATEGORIES.includes(m.category)) return 'category galat hai';
  if (!RATINGS.includes(m.ageRating)) return 'ageRating galat hai';
  if (!/^https?:\/\/[^\s/]+\/\S+$/.test(m.streamUrl || '')) return 'streamUrl poora video URL hona chahiye';
  if (!Array.isArray(m.translations) || !m.translations.length ||
      !m.translations.every((t) => t && typeof t.langCode === 'string' && typeof t.title === 'string' && t.title))
    return 'translations mein langCode aur title zaroori hain';
  if (m.midRollSeconds !== undefined && !(Array.isArray(m.midRollSeconds) &&
      m.midRollSeconds.every((n) => Number.isInteger(n) && n > 0)))
    return 'midRollSeconds positive numbers ki list ho';
  return null;
}

http.createServer((req, res) => {
  const url = new URL(req.url, 'http://x');
  if (req.method === 'OPTIONS') return send(res, 204, '', 'text/plain');

  if (req.method === 'GET' && (url.pathname === '/' || url.pathname === '/admin'))
    return send(res, 200, fs.readFileSync(path.join(__dirname, 'admin.html'), 'utf8'), 'text/html');

  if (req.method === 'GET' && url.pathname === '/v1/media') {
    const kids = url.searchParams.get('kids') === '1';
    return send(res, 200, load().filter((m) => !kids || m.isKidsSafe));
  }

  if (req.method === 'POST' && url.pathname === '/v1/admin/media') {
    if (!crypto.timingSafeEqual(hash(req.headers['x-admin-key']), hash(KEY)))
      return send(res, 401, { error: 'Admin key galat hai' });
    const chunks = [];
    let size = 0;
    req.on('data', (c) => {
      size += c.length;
      if (size > 100000) return req.destroy();
      chunks.push(c);
    });
    req.on('end', () => {
      try {
        const m = JSON.parse(Buffer.concat(chunks).toString('utf8'));
        const error = validate(m);
        if (error) return send(res, 400, { error });
        const item = {
          id: m.id,
          category: m.category,
          ageRating: m.ageRating,
          streamUrl: m.streamUrl,
          // server khud tay karta hai, client par bharosa nahi
          isKidsSafe: m.category === 'cartoon' && ['U', 'U/A 7+'].includes(m.ageRating),
          midRollSeconds: m.category === 'cartoon' ? [] : [...new Set(m.midRollSeconds || [])].sort((a, b) => a - b),
          translations: m.translations,
        };
        save([...load().filter((x) => x.id !== item.id), item]);
        send(res, 200, { ok: true, item });
      } catch (e) {
        send(res, 400, { error: String(e.message) });
      }
    });
    return;
  }
  send(res, 404, { error: 'Not found' });
}).listen(PORT, () => console.log(`GW OTT API: http://localhost:${PORT}`));
