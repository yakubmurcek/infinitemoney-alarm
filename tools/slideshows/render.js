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

// Native TikTok photo-post look (from the top "ceo morning routine" photo posts, 2026-11-24): a full-bleed moody
// photo, TikTok Sans in white with a soft shadow, centered, nothing else. Photos are Pexels (free, no credit needed).
const photo = (name) => 'data:image/jpeg;base64,' + fs.readFileSync(path.join(assets, 'photos', name)).toString('base64');
const css = `
@import url('https://fonts.googleapis.com/css2?family=TikTok+Sans:wght@500;600;700;800&display=block');
*{margin:0;box-sizing:border-box}
body{width:1080px;height:1920px;overflow:hidden;font-family:'TikTok Sans',sans-serif;color:#fff;background:#000;position:relative}
.bg{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;filter:brightness(.62) saturate(.9)}
.shade{position:absolute;inset:0;background:radial-gradient(ellipse 90% 45% at 50% 50%,rgba(0,0,0,.38),rgba(0,0,0,0) 70%)}
.txt{position:absolute;left:90px;right:90px;top:50%;transform:translateY(-50%);text-align:center;
 text-shadow:0 2px 6px rgba(0,0,0,.75),0 0 24px rgba(0,0,0,.45)}
.t{font-weight:700;font-size:76px;line-height:1.18;letter-spacing:-.01em;text-wrap:balance}
.s{font-weight:600;font-size:48px;line-height:1.28;margin-top:30px;text-wrap:balance}
.time{font-weight:800;font-size:150px;line-height:1;letter-spacing:-.02em}
.who{font-weight:700;font-size:58px;margin-top:22px}
.role{font-weight:600;font-size:40px;margin-top:6px;opacity:.9}
.src{position:absolute;left:0;right:0;bottom:430px;text-align:center;font-weight:600;font-size:32px;color:rgba(255,255,255,.88);
 text-shadow:0 1px 4px rgba(0,0,0,.8)}
.app .txt{top:170px;transform:none}
.shot{position:absolute;left:50%;top:470px;transform:translateX(-50%);width:460px;height:760px;border-radius:52px;overflow:hidden;
 box-shadow:0 30px 90px rgba(0,0,0,.7);border:2px solid rgba(255,255,255,.18)}
.shot img{display:block;width:100%;height:100%;object-fit:cover;object-position:top}
.search{position:absolute;left:90px;right:90px;top:1280px;text-align:center;text-wrap:balance;font-weight:700;font-size:54px;line-height:1.25;
 text-shadow:0 2px 6px rgba(0,0,0,.75),0 0 24px rgba(0,0,0,.45)}
`;

const plain = (t) => esc(t).replace(/\*/g, '');

function slideHtml(s) {
  let body;
  if (s.type === 'cover' || s.type === 'text') {
    body = `<div class="shade"></div><div class="txt"><div class="t">${plain(s.title)}</div>${s.sub ? `<div class="s">${esc(s.sub)}</div>` : ''}</div>`;
  } else if (s.type === 'person') {
    const time = /h$/.test(s.time) ? s.time.replace(' h', ' hours') : s.time;
    body = `<div class="shade"></div><div class="txt">${s.num ? `<div class="s" style="margin:0 0 18px">${esc(s.num)}</div>` : ''}
      <div class="time">${esc(time)}${/h$/.test(s.time) ? '' : `<span style="font-size:70px"> am</span>`}</div>
      <div class="who">${esc(s.name)}</div><div class="role">${esc(s.role)}</div><div class="s">${esc(s.habit)}</div></div>
      ${s.source ? `<div class="src">Source: ${esc(s.source)}</div>` : ''}`;
  } else if (s.type === 'app') {
    body = `<div class="app"><div class="txt"><div class="t">${plain(s.title)}</div>${s.sub ? `<div class="s" style="margin-top:20px">${esc(s.sub)}</div>` : ''}</div>
      <div class="shot"><img src="${img('app-list-tech.png')}"></div>
      <div class="search">${esc(s.ctaSub || '')}</div></div>`;
  }
  return `<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body><img class="bg" src="${photo(s.photo)}"${s.dim ? ` style="filter:brightness(${s.dim}) saturate(.9)"` : ''}>${body}</body></html>`;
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
      await page.setContent(slideHtml(s), { waitUntil: 'networkidle' });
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
