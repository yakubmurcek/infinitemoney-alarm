// Renders slideshow PNGs (1080x1920) from slides.json and an MP4 per show for Shorts/Reels.
// Usage: NODE_PATH=<dir with playwright> node tools/slideshows/render.js [show-id]
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');
const { chromium } = require('playwright');

const root = path.resolve(__dirname, '../../docs/growth/slideshows');
const assets = path.join(root, 'assets');
const shows = JSON.parse(fs.readFileSync(path.join(root, 'slides.json'), 'utf8'));
const only = process.argv[2];

const img = (name) => 'data:image/png;base64,' + fs.readFileSync(path.join(assets, name)).toString('base64');
const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;');

// The App Store frames' sunrise look (scripts/store-frames/sunrise.html): bold serif headlines with one
// amber italic word, glass cards, and a sky that warms slide by slide until the sun is up on the last one.
const css = `
@import url('https://fonts.googleapis.com/css2?family=Source+Serif+4:ital,opsz,wght@0,8..60,700;1,8..60,600&family=Inter:wght@500;600;700;800&display=block');
*{margin:0;box-sizing:border-box}
:root{--ink:#FBF6F1;--sub:rgba(251,246,241,.78);--amber:#FFC37A}
body{width:1080px;height:1920px;overflow:hidden;font-family:Inter,sans-serif;color:var(--ink);background:#070A22;position:relative}
svg.bg{position:absolute;inset:0;z-index:0}
.grain{position:absolute;inset:0;z-index:20;opacity:.08;mix-blend-mode:overlay;pointer-events:none;
 background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='300' height='300'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='.85' numOctaves='3' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>")}
.top{position:absolute;left:84px;right:140px;top:200px;z-index:10}
.eyebrow{font:700 28px Inter;letter-spacing:.3em;text-transform:uppercase;color:var(--sub);margin-bottom:26px}
h1{font-family:'Source Serif 4',serif;font-weight:700;font-size:112px;line-height:1.0;letter-spacing:-.025em;
 text-shadow:0 4px 40px rgba(7,10,34,.45);text-wrap:balance}
h1 i{font-weight:600;color:var(--amber)}
.sub{font:500 44px/1.32 Inter;color:var(--sub);margin-top:34px;letter-spacing:-.01em}
.sub b{color:var(--ink);font-weight:700}
.glass{position:absolute;z-index:12;color:var(--ink);border-radius:56px;
 background:linear-gradient(160deg,rgba(255,255,255,.20),rgba(255,255,255,.06) 45%,rgba(255,255,255,.10));
 backdrop-filter:blur(30px) saturate(125%);border:2px solid rgba(255,255,255,.32);
 box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 30px 80px rgba(8,4,30,.45)}
.lab{font:700 26px Inter;letter-spacing:.24em;text-transform:uppercase;color:var(--sub)}
.big{font:800 176px/1 Inter;letter-spacing:-.04em;margin-top:8px}
.person{left:84px;right:140px;top:700px;padding:50px 52px;display:flex;align-items:center;gap:44px}
.avatar{width:260px;height:260px;flex:none;border-radius:50%;background:#fff;border:5px solid rgba(255,255,255,.5);overflow:hidden}
.avatar img{width:100%;height:100%}
.src{position:absolute;left:84px;right:140px;top:1110px;z-index:10;font:500 26px Inter;color:rgba(251,246,241,.62)}
.phone{position:absolute;z-index:6;left:320px;top:540px;width:400px;height:846px;padding:12px;border-radius:66px;background:#05050A;
 transform:rotate(-7deg);box-shadow:0 0 0 3px rgba(255,255,255,.16) inset,0 0 0 1px rgba(0,0,0,.6),0 60px 140px rgba(5,3,20,.6)}
.screen{width:100%;height:100%;border-radius:55px;overflow:hidden;position:relative;background:#06050f}
.screen img{width:100%;height:100%;display:block}
.island{position:absolute;top:11px;left:50%;transform:translateX(-50%);width:127px;height:37px;border-radius:19px;background:#000}
.status{position:absolute;top:11px;left:0;right:0;height:37px;display:flex;align-items:center;justify-content:space-between;padding:0 30px 0 0;color:#fff}
.status .clock{width:134px;text-align:center;font:600 17px -apple-system,'SF Pro Text',Inter,sans-serif}
.status .icons{display:flex;align-items:center;gap:5px}
.alarm{left:84px;top:1010px;padding:30px 44px}
.alarm .big{font-size:110px}
.cta{position:absolute;z-index:12;left:84px;right:84px;top:1300px;display:flex;align-items:center;gap:28px;padding:26px 34px;border-radius:44px}
.icon{width:112px;height:112px;border-radius:26px;box-shadow:0 8px 30px #0008}
.cta-name{font:800 46px Inter}
.cta-sub{font:600 30px Inter;color:var(--sub);margin-top:4px}
`;

const accent = (t) => esc(t).replace(/\*(.+?)\*/g, '<i>$1</i>');

// Sky for slide i of n: night at the start, the sun up at the end (like the store strip, read top to bottom).
function sky(p) {
  const mix = (a, b) => '#' + [0, 2, 4].map((k) => Math.round(parseInt(a.substr(k + 1, 2), 16) * (1 - p) + parseInt(b.substr(k + 1, 2), 16) * p).toString(16).padStart(2, '0')).join('');
  const W = 1080, H = 1920, sunY = 2000 - 470 * p;
  const hill = (base, parts, fill) => {
    let d = `M-20,${H}`;
    for (let x = -20; x <= W + 20; x += 20) { let y = base; for (const [a, f, ph] of parts) y += a * Math.sin(x / f + ph); d += ` L${x},${y.toFixed(1)}`; }
    return `<path d="${d} L${W + 20},${H} Z" fill="${fill}"/>`;
  };
  let stars = '';
  for (let i = 0; i < 70; i++) {
    const x = (i * 397) % W, y = (i * 233) % 1300, r = 1 + (i % 3) * 0.6;
    stars += `<circle cx="${x}" cy="${y}" r="${r}" fill="#fff" opacity="${((0.25 + (i % 5) * 0.12) * (1 - p * 0.8)).toFixed(2)}"/>`;
  }
  return `<svg class="bg" width="${W}" height="${H}"><defs>
    <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0" stop-color="#070A22"/><stop offset=".35" stop-color="${mix('#0d0f2e', '#2a1648')}"/>
      <stop offset=".62" stop-color="${mix('#1a1440', '#8A3A6A')}"/><stop offset=".82" stop-color="${mix('#2a1a50', '#E9866E')}"/>
      <stop offset="1" stop-color="${mix('#3A1A55', '#F59A6C')}"/></linearGradient>
    <radialGradient id="halo" cx="540" cy="${sunY}" r="900" gradientUnits="userSpaceOnUse">
      <stop offset="0" stop-color="#FFD9A6" stop-opacity="${(0.15 + 0.8 * p).toFixed(2)}"/><stop offset=".25" stop-color="#FFB07A" stop-opacity="${(0.1 + 0.45 * p).toFixed(2)}"/>
      <stop offset=".6" stop-color="#F0768A" stop-opacity="${(0.05 + 0.15 * p).toFixed(2)}"/><stop offset="1" stop-color="#F0768A" stop-opacity="0"/></radialGradient>
    <radialGradient id="sun" cx=".5" cy=".42" r=".6"><stop offset="0" stop-color="#FFF6E6"/><stop offset=".55" stop-color="#FFD7A0"/><stop offset="1" stop-color="#FFAE72"/></radialGradient></defs>
    <rect width="${W}" height="${H}" fill="url(#sky)"/>${stars}
    <rect width="${W}" height="${H}" fill="url(#halo)"/>
    <circle cx="540" cy="${sunY}" r="190" fill="url(#sun)"/>
    <circle cx="540" cy="1900" r="980" fill="none" stroke="rgba(255,195,122,.35)" stroke-width="3"/>
    ${hill(1640, [[26, 140, 0.4], [14, 60, 1.3]], '#5a2a62')}
    ${hill(1720, [[30, 170, 2.1], [12, 70, 0.2]], '#3a1a4e')}
    ${hill(1810, [[22, 120, 1.0], [10, 50, 2.6]], '#1d1036')}</svg>`;
}

const statusBar = `<div class="status"><span class="clock">9:41</span><span class="icons"><svg width="19" height="12" viewBox="0 0 19 12"><rect x="0" y="8" width="3.2" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3.2" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3.2" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3.2" height="12" rx="1" fill="#fff"/></svg><svg width="17" height="12" viewBox="0 0 17 12"><g fill="none" stroke="#fff" stroke-width="2.1" stroke-linecap="round"><path d="M3.68 6.55A6.7 6.7 0 0 1 13.32 6.55"/><path d="M1.16 4.11A10.2 10.2 0 0 1 15.84 4.11"/></g><path d="M8.5 11.5L5.91 8.70A3.6 3.6 0 0 1 11.09 8.70Z" fill="#fff" stroke="#fff" stroke-width=".8" stroke-linejoin="round"/></svg><svg width="28" height="13" viewBox="0 0 28 13"><rect x=".5" y=".5" width="24" height="12" rx="3.8" fill="none" stroke="#fff" stroke-opacity=".4"/><rect x="2.5" y="2.5" width="20" height="8" rx="2.2" fill="#fff"/><path d="M26 4.5v4c.8-.3 1.3-1.1 1.3-2s-.5-1.7-1.3-2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div class="island"></div>`;

function slideHtml(s, p) {
  let body;
  if (s.type === 'cover' || s.type === 'text') {
    body = `<div class="top" style="top:${s.type === 'cover' ? 330 : 420}px">${s.kicker ? `<div class="eyebrow">${esc(s.kicker)}</div>` : ''}
      <h1>${accent(s.title)}</h1>${s.sub ? `<div class="sub">${esc(s.sub)}</div>` : ''}</div>`;
  } else if (s.type === 'person') {
    // The role leads, so a name the viewer doesn't know still means something ("CEO, Disney").
    body = `<div class="top"><div class="eyebrow">${s.num ? esc(s.num) + ' · ' : ''}${esc(s.role)}</div>
      <h1>${esc(s.name)}</h1><div class="sub">${esc(s.habit)}</div></div>
      <div class="glass person"><div class="avatar"><img src="${img(s.avatar + '.png')}"></div>
        <div><div class="lab">${/h$/.test(s.time) ? 'Sleeps' : 'Wakes'}</div><div class="big">${esc(s.time)}</div></div></div>
      ${s.source ? `<div class="src">Source: ${esc(s.source)}</div>` : ''}`;
  } else if (s.type === 'app') {
    body = `<div class="top" style="top:170px"><h1 style="font-size:88px">${accent(s.title)}</h1>${s.sub ? `<div class="sub" style="margin-top:20px">${esc(s.sub)}</div>` : ''}</div>
      <div class="phone"><div class="screen"><img src="${img('app-list.png')}">${statusBar}</div></div>
      ${s.card ? `<div class="glass alarm"><div class="lab">Alarm</div><div class="big">${esc(s.card)}</div></div>` : ''}
      <div class="glass cta"><img class="icon" src="${img('icon.png')}">
        <div><div class="cta-name">${esc(s.cta)}</div><div class="cta-sub">${esc(s.ctaSub || '')}</div></div></div>`;
  }
  return `<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body>${sky(p)}${body}<div class="grain"></div></body></html>`;
}

(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome' });
  const page = await browser.newPage({ viewport: { width: 1080, height: 1920 } });
  for (const show of shows) {
    if (only && show.id !== only) continue;
    const dir = path.join(root, show.id);
    fs.rmSync(dir, { recursive: true, force: true });
    fs.mkdirSync(dir, { recursive: true });
    const files = [];
    for (const [i, s] of show.slides.entries()) {
      await page.setContent(slideHtml(s, i / (show.slides.length - 1)), { waitUntil: 'networkidle' });
      await page.evaluate(() => document.fonts.ready);
      const f = path.join(dir, `${String(i + 1).padStart(2, '0')}.png`);
      await page.screenshot({ path: f });
      files.push(f);
    }
    // MP4 for Shorts/Reels: cover holds 2.5 s, other slides 2 s, last slide 3.5 s.
    const list = path.join(dir, 'frames.txt');
    const lines = files.map((f, i) => `file '${f}'\nduration ${i === 0 ? 2.5 : i === files.length - 1 ? 3.5 : 2}`);
    fs.writeFileSync(list, lines.join('\n') + `\nfile '${files[files.length - 1]}'\n`);
    execFileSync('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'concat', '-safe', '0', '-i', list,
      '-vf', 'fps=30,format=yuv420p', '-c:v', 'libx264', '-movflags', '+faststart', path.join(dir, `${show.id}.mp4`)]);
    fs.unlinkSync(list);
    console.log(`${show.id}: ${files.length} slides + mp4`);
  }
  await browser.close();
})();
