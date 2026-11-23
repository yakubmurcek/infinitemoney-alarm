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
h1{font-family:'Instrument Serif',serif;font-style:italic;font-weight:400;font-size:124px;line-height:1.02}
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
.app h1{font-size:84px;max-width:880px}
/* iPhone 15-style frame; the screen keeps the screenshot's real 1284x2778 ratio */
.phone{width:452px;height:956px;margin-top:44px;padding:13px;border-radius:72px;background:#050409;position:relative;
 box-shadow:0 0 0 3px #3b3850,0 0 0 5px #15131f,0 30px 120px #7b5cff55}
.phone:before,.phone:after{content:'';position:absolute;width:5px;border-radius:3px;background:#3b3850}
.phone:before{left:-8px;top:190px;height:120px;box-shadow:0 -90px 0 -1px #3b3850}
.phone:after{right:-8px;top:250px;height:150px}
.screen{width:100%;height:100%;border-radius:59px;overflow:hidden;position:relative;background:#06050f}
.screen img{width:100%;height:100%;display:block}
.island{position:absolute;top:15px;left:50%;transform:translateX(-50%);width:122px;height:36px;border-radius:18px;background:#000}
.status{position:absolute;top:19px;left:0;right:0;display:flex;justify-content:space-between;padding:0 44px 0 52px;
 font:600 21px Inter,sans-serif;color:#fff}
.status i{display:inline-block;width:34px;height:16px;border:2px solid #ffffffaa;border-radius:5px;position:relative;vertical-align:-2px}
.status i:after{content:'';position:absolute;inset:2px 6px 2px 2px;background:#fff;border-radius:2px}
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
        <div class="status"><span>9:41</span><span>5G <i></i></span></div><div class="island"></div></div></div>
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
