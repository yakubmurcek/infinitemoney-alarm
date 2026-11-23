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
const timeColor = (t) => (parseInt(t, 10) < 6 ? '#f39bb4' : parseInt(t, 10) < 7 ? '#f5c46b' : '#9fb7ff');

const css = `
@import url('https://fonts.googleapis.com/css2?family=Instrument+Serif:ital@0;1&family=Inter:wght@400;600;800&display=block');
*{margin:0;box-sizing:border-box}
body{width:1080px;height:1920px;overflow:hidden;font-family:Inter,sans-serif;color:#f4efe6;
 background:radial-gradient(ellipse at 50% 0%,#2a2160 0%,#130f2e 55%,#0a0818 100%);position:relative}
.stars{position:absolute;inset:0;background-image:radial-gradient(1.5px 1.5px at 12% 18%,#fff8,transparent),
 radial-gradient(1.5px 1.5px at 78% 9%,#fff8,transparent),radial-gradient(2px 2px at 64% 31%,#fff6,transparent),
 radial-gradient(1.5px 1.5px at 30% 44%,#fff5,transparent),radial-gradient(1.5px 1.5px at 88% 52%,#fff6,transparent),
 radial-gradient(2px 2px at 8% 70%,#fff5,transparent),radial-gradient(1.5px 1.5px at 52% 82%,#fff4,transparent)}
.safe{position:absolute;left:90px;right:150px;top:220px;bottom:430px;display:flex;flex-direction:column;justify-content:center}
.kicker{font-weight:600;letter-spacing:.28em;text-transform:uppercase;font-size:30px;color:#c9c2e8;margin-bottom:36px}
/* Headlines in bold sans: the thin italic serif was hard to read on a phone (Jakub, 2026-11-24) */
h1{font-weight:800;font-size:104px;line-height:1.08;letter-spacing:-.02em}
.sub{font-size:44px;line-height:1.35;color:#d8d2ee;margin-top:44px}
.avatar{width:330px;height:330px;border-radius:50%;background:#fff;border:6px solid #ffffff22;overflow:hidden}
.avatar img{width:100%;height:100%}
.time{font-weight:800;font-size:220px;letter-spacing:-.03em;line-height:1;margin-top:40px}
.name{font-family:'Instrument Serif',serif;font-style:italic;font-size:96px;margin-top:10px}
.role{font-size:38px;color:#c9c2e8;margin-top:6px}
.habit{font-size:46px;line-height:1.35;margin-top:44px}
.num{position:absolute;top:120px;left:90px;font-size:34px;font-weight:600;color:#c9c2e8}
.src{position:absolute;left:90px;right:150px;bottom:360px;font-size:24px;color:#8f88b5}
.app{position:absolute;left:90px;right:90px;top:150px;display:flex;flex-direction:column;align-items:center;text-align:center}
.app h1{font-size:68px;line-height:1.15;max-width:900px;text-wrap:balance}
/* iPhone 15-style frame; the screen keeps the screenshot's real 1284x2778 ratio */
.phone{width:452px;height:956px;margin-top:44px;padding:13px;border-radius:72px;background:#050409;position:relative;
 box-shadow:0 0 0 3px #3b3850,0 0 0 5px #15131f,0 30px 120px #7b5cff55}
.phone:before,.phone:after{content:'';position:absolute;width:5px;border-radius:3px;background:#3b3850}
.phone:before{left:-8px;top:190px;height:120px;box-shadow:0 -90px 0 -1px #3b3850}
.phone:after{right:-8px;top:250px;height:150px}
.screen{width:100%;height:100%;border-radius:59px;overflow:hidden;position:relative;background:#06050f}
.screen img{width:100%;height:100%;display:block}
/* iOS status bar at real scale: 393pt screen -> 426px here (x1.084), bar 54pt, island 126x37pt at 11pt */
.island{position:absolute;top:12px;left:50%;transform:translateX(-50%);width:137px;height:40px;border-radius:20px;background:#000}
.status{position:absolute;top:12px;left:0;right:0;height:40px;display:flex;align-items:center;justify-content:space-between;
 padding:0 34px 0 0;color:#fff}
.status .clock{width:144px;text-align:center;font:600 18.5px -apple-system,'SF Pro Text',Inter,sans-serif;letter-spacing:-.01em}
.status .icons{display:flex;align-items:center;gap:6px}
.cta{display:flex;align-items:center;gap:30px;margin-top:48px;text-align:left}
.icon{width:128px;height:128px;border-radius:30px;box-shadow:0 8px 30px #0008}
.cta-name{font-size:50px;font-weight:800}
.cta-sub{font-size:36px;color:#c9c2e8;margin-top:6px}
`;

function slideHtml(s) {
  let body;
  if (s.type === 'cover' || s.type === 'text') {
    body = `<div class="safe">${s.kicker ? `<div class="kicker">${esc(s.kicker)}</div>` : ''}
      <h1>${esc(s.title)}</h1>${s.sub ? `<div class="sub">${esc(s.sub)}</div>` : ''}</div>`;
  } else if (s.type === 'person') {
    body = `${s.num ? `<div class="num">${esc(s.num)}</div>` : ''}<div class="safe">
      <div class="avatar"><img src="${img(s.avatar + '.png')}"></div>
      <div class="time" style="color:${timeColor(s.time)}">${esc(s.time)}</div>
      <div class="name">${esc(s.name)}</div><div class="role">${esc(s.role)}</div>
      <div class="habit">${esc(s.habit)}</div></div>
      ${s.source ? `<div class="src">Source: ${esc(s.source)}</div>` : ''}`;
  } else if (s.type === 'app') {
    body = `<div class="app">
      <h1>${esc(s.title)}</h1>
      <div class="phone"><div class="screen"><img src="${img('app-list.png')}">
        <div class="status"><span class="clock">9:41</span><span class="icons"><svg width="19" height="12" viewBox="0 0 19 12"><rect x="0" y="8" width="3.2" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3.2" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3.2" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3.2" height="12" rx="1" fill="#fff"/></svg><svg width="17" height="12" viewBox="0 0 17 12"><g fill="none" stroke="#fff" stroke-width="2.1" stroke-linecap="round"><path d="M3.68 6.55A6.7 6.7 0 0 1 13.32 6.55"/><path d="M1.16 4.11A10.2 10.2 0 0 1 15.84 4.11"/></g><path d="M8.5 11.5L5.91 8.70A3.6 3.6 0 0 1 11.09 8.70Z" fill="#fff" stroke="#fff" stroke-width=".8" stroke-linejoin="round"/></svg><svg width="28" height="13" viewBox="0 0 28 13"><rect x=".5" y=".5" width="24" height="12" rx="3.8" fill="none" stroke="#fff" stroke-opacity=".4"/><rect x="2.5" y="2.5" width="20" height="8" rx="2.2" fill="#fff"/><path d="M26 4.5v4c.8-.3 1.3-1.1 1.3-2s-.5-1.7-1.3-2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div class="island"></div></div></div>
      <div class="cta"><img class="icon" src="${img('icon.png')}">
        <div><div class="cta-name">${esc(s.cta)}</div><div class="cta-sub">${esc(s.ctaSub || '')}</div></div></div></div>`;
  }
  return `<!doctype html><html><head><meta charset="utf-8"><style>${css}</style></head><body><div class="stars"></div>${body}</body></html>`;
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
