// Renders slideshow PNGs (1080x1920) from slides.json and an MP4 per show for Shorts/Reels.
// Usage: NODE_PATH=<dir with playwright> node tools/slideshows/render.js [show-id]
// Each show has its own look (Jakub, 2026-11-24: "all of these reels are completely the same"):
//   photo   - native TikTok photo post: full-bleed moody Pexels photo, centered white TikTok Sans
//   sunrise - the App Store frames' look: sky warms to sunrise, bold serif, glass cards, tilted phone
//   paper   - light text post: warm paper background, black type, big orange times
// Every last slide shows the app in the same real iPhone (true screen ratio, Dynamic Island, iOS status bar).
const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');
const { chromium } = (() => { try { return require('playwright'); } catch { return require('playwright-core'); } })();

const root = path.resolve(__dirname, '../../docs/growth/slideshows');
const assets = path.join(root, 'assets');
const shows = JSON.parse(fs.readFileSync(path.join(root, 'slides.json'), 'utf8'));
const only = process.argv[2];

const img = (name) => 'data:image/png;base64,' + fs.readFileSync(path.join(assets, name)).toString('base64');
const photo = (name) => 'data:image/jpeg;base64,' + fs.readFileSync(path.join(assets, 'photos', name)).toString('base64');
const esc = (s) => String(s).replace(/&/g, '&amp;').replace(/</g, '&lt;');
const plain = (t) => esc(t).replace(/\*/g, '');
const accent = (t) => esc(t).replace(/\*(.+?)\*/g, '<i>$1</i>');
const isHours = (s) => /h$/.test(s.time);

const fonts = `@import url('https://fonts.googleapis.com/css2?family=TikTok+Sans:wght@500;600;700;800&family=Source+Serif+4:ital,opsz,wght@0,8..60,700;1,8..60,600&family=Inter:wght@500;600;700;800&display=block');`;

// ---- The real iPhone, shared by all looks -------------------------------------------------------------------
// Screen keeps the iPhone's 1284x2778 ratio, so the app shot is never stretched or cropped.
const phoneCss = `
.phone{position:absolute;z-index:6;width:var(--pw);height:calc((var(--pw) - 24px) * 2778 / 1284 + 24px);padding:12px;border-radius:calc(var(--pw) * .165);
 background:#05050A;box-shadow:0 0 0 3px rgba(255,255,255,.16) inset,0 0 0 1px rgba(0,0,0,.6),0 50px 120px rgba(5,3,20,.55)}
.phone:before,.phone:after{content:"";position:absolute;width:5px;border-radius:3px;background:#1a1a22}
.phone:before{left:-5px;top:22%;height:11%}.phone:after{right:-5px;top:26%;height:16%}
.screen{width:100%;height:100%;border-radius:calc(var(--pw) * .138);overflow:hidden;position:relative;
 background:radial-gradient(ellipse 120% 60% at 90% 70%,#1c1640,#06050f 70%)}
.screen>img{width:100%;height:auto;display:block}
.island{position:absolute;top:11px;left:50%;transform:translateX(-50%);width:32%;height:37px;border-radius:19px;background:#000}
.status{position:absolute;top:11px;left:0;right:0;height:37px;display:flex;align-items:center;justify-content:space-between;padding:0 7.5% 0 0;color:#fff}
.status .clock{width:34%;text-align:center;font:600 17px -apple-system,'SF Pro Text',Inter,sans-serif}
.status .icons{display:flex;align-items:center;gap:5px}`;
const statusBar = `<div class="status"><span class="clock">9:41</span><span class="icons"><svg width="19" height="12" viewBox="0 0 19 12"><rect x="0" y="8" width="3.2" height="4" rx="1" fill="#fff"/><rect x="5" y="5.5" width="3.2" height="6.5" rx="1" fill="#fff"/><rect x="10" y="3" width="3.2" height="9" rx="1" fill="#fff"/><rect x="15" y="0" width="3.2" height="12" rx="1" fill="#fff"/></svg><svg width="17" height="12" viewBox="0 0 17 12"><g fill="none" stroke="#fff" stroke-width="2.1" stroke-linecap="round"><path d="M3.68 6.55A6.7 6.7 0 0 1 13.32 6.55"/><path d="M1.16 4.11A10.2 10.2 0 0 1 15.84 4.11"/></g><path d="M8.5 11.5L5.91 8.70A3.6 3.6 0 0 1 11.09 8.70Z" fill="#fff" stroke="#fff" stroke-width=".8" stroke-linejoin="round"/></svg><svg width="28" height="13" viewBox="0 0 28 13"><rect x=".5" y=".5" width="24" height="12" rx="3.8" fill="none" stroke="#fff" stroke-opacity=".4"/><rect x="2.5" y="2.5" width="20" height="8" rx="2.2" fill="#fff"/><path d="M26 4.5v4c.8-.3 1.3-1.1 1.3-2s-.5-1.7-1.3-2z" fill="#fff" fill-opacity=".45"/></svg></span></div><div class="island"></div>`;
// The screen is the live app's Bezos detail (full height, no Iger or Wintour; Bezos 8h matches show 2's slide).
const phone = (style) => `<div class="phone" style="${style}"><div class="screen"><img src="${img('app-detail-bezos.png')}">${statusBar}</div></div>`;

// ---- photo: native TikTok photo post (top "ceo morning routine" photo posts, 2026-11-24) ---------------------
const photoLook = {
  css: `
body{font-family:'TikTok Sans',sans-serif;color:#fff;background:#000}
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
.app .txt{top:150px;transform:none}
.search{position:absolute;left:90px;right:90px;top:1330px;text-align:center;text-wrap:balance;font-weight:700;font-size:54px;line-height:1.25;
 text-shadow:0 2px 6px rgba(0,0,0,.75),0 0 24px rgba(0,0,0,.45)}`,
  slide(s) {
    let body;
    if (s.type === 'cover' || s.type === 'text') {
      body = `<div class="shade"></div><div class="txt"><div class="t">${plain(s.title)}</div>${s.sub ? `<div class="s">${esc(s.sub)}</div>` : ''}</div>`;
    } else if (s.type === 'person') {
      body = `<div class="shade"></div><div class="txt">${s.num ? `<div class="s" style="margin:0 0 18px">${esc(s.num)}</div>` : ''}
        <div class="time">${esc(isHours(s) ? s.time.replace(' h', ' hours') : s.time)}${isHours(s) ? '' : '<span style="font-size:70px"> am</span>'}</div>
        <div class="who">${esc(s.name)}</div><div class="role">${esc(s.role)}</div><div class="s">${esc(s.habit)}</div></div>
        ${s.source ? `<div class="src">Source: ${esc(s.source)}</div>` : ''}`;
    } else {
      body = `<div class="app"><div class="txt"><div class="t">${plain(s.title)}</div>${s.sub ? `<div class="s" style="margin-top:20px">${esc(s.sub)}</div>` : ''}</div>
        ${phone('--pw:380px;left:350px;top:440px')}<div class="search">${esc(s.ctaSub || '')}</div></div>`;
    }
    return `<img class="bg" src="${photo(s.photo)}"${s.dim ? ` style="filter:brightness(${s.dim}) saturate(.9)"` : ''}>${body}`;
  },
};

// ---- sunrise: the App Store frames' look (scripts/store-frames/sunrise.html) ---------------------------------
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
const sunriseLook = {
  css: `
:root{--ink:#FBF6F1;--sub:rgba(251,246,241,.78);--amber:#FFC37A}
body{font-family:Inter,sans-serif;color:var(--ink);background:#070A22}
svg.bg{position:absolute;inset:0;z-index:0}
.grain{position:absolute;inset:0;z-index:20;opacity:.08;mix-blend-mode:overlay;pointer-events:none;
 background-image:url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='300' height='300'><filter id='n'><feTurbulence type='fractalNoise' baseFrequency='.85' numOctaves='3' stitchTiles='stitch'/></filter><rect width='100%' height='100%' filter='url(%23n)'/></svg>")}
.top{position:absolute;left:84px;right:140px;top:200px;z-index:10}
.eyebrow{font:700 28px Inter;letter-spacing:.3em;text-transform:uppercase;color:var(--sub);margin-bottom:26px}
h1{font-family:'Source Serif 4',serif;font-weight:700;font-size:112px;line-height:1.0;letter-spacing:-.025em;
 text-shadow:0 4px 40px rgba(7,10,34,.45);text-wrap:balance}
h1 i{font-weight:600;color:var(--amber)}
.sub{font:500 44px/1.32 Inter;color:var(--sub);margin-top:34px;letter-spacing:-.01em}
.glass{position:absolute;z-index:12;color:var(--ink);border-radius:56px;
 background:linear-gradient(160deg,rgba(255,255,255,.20),rgba(255,255,255,.06) 45%,rgba(255,255,255,.10));
 backdrop-filter:blur(30px) saturate(125%);border:2px solid rgba(255,255,255,.32);
 box-shadow:inset 0 2px 0 rgba(255,255,255,.5),0 30px 80px rgba(8,4,30,.45)}
.lab{font:700 26px Inter;letter-spacing:.24em;text-transform:uppercase;color:var(--sub)}
.big{font:800 176px/1 Inter;letter-spacing:-.04em;margin-top:8px}
.person{left:84px;right:140px;top:720px;padding:50px 52px;display:flex;align-items:center;gap:44px}
.avatar{width:260px;height:260px;flex:none;border-radius:50%;background:#fff;border:5px solid rgba(255,255,255,.5);overflow:hidden}
.avatar img{width:100%;height:100%}
.src{position:absolute;left:84px;right:140px;top:1130px;z-index:10;font:500 28px Inter;color:rgba(251,246,241,.7)}
.alarm{left:84px;top:1010px;padding:30px 44px}
.alarm .big{font-size:110px}
.cta{position:absolute;z-index:12;left:84px;right:84px;top:1300px;display:flex;align-items:center;gap:28px;padding:26px 34px;border-radius:44px}
.icon{width:112px;height:112px;border-radius:26px;box-shadow:0 8px 30px #0008}
.cta-name{font:800 46px Inter}
.cta-sub{font:600 30px Inter;color:#fff;margin-top:4px;text-shadow:0 1px 3px rgba(60,20,40,.5)}`,
  slide(s, p) {
    let body;
    if (s.type === 'cover' || s.type === 'text') {
      body = `<div class="top" style="top:${s.type === 'cover' ? 330 : 420}px">${s.kicker ? `<div class="eyebrow">${esc(s.kicker)}</div>` : ''}
        <h1>${accent(s.title)}</h1>${s.sub ? `<div class="sub">${esc(s.sub)}</div>` : ''}</div>`;
    } else if (s.type === 'person') {
      // The role leads, so a name the viewer doesn't know still means something.
      body = `<div class="top"><div class="eyebrow">${s.num ? esc(s.num) + ' · ' : ''}${esc(s.role)}</div>
        <h1>${esc(s.name)}</h1><div class="sub">${esc(s.habit)}</div></div>
        <div class="glass person"><div class="avatar"><img src="${img(s.avatar + '.png')}"></div>
          <div><div class="lab">${isHours(s) ? 'Sleeps' : 'Wakes'}</div><div class="big">${esc(s.time)}</div></div></div>
        ${s.source ? `<div class="src">Source: ${esc(s.source)}</div>` : ''}`;
    } else {
      body = `<div class="top" style="top:170px"><h1 style="font-size:88px">${accent(s.title)}</h1>${s.sub ? `<div class="sub" style="margin-top:20px">${esc(s.sub)}</div>` : ''}</div>
        ${phone('--pw:400px;left:340px;top:560px;transform:rotate(-7deg)')}
        ${s.card ? `<div class="glass alarm"><div class="lab">Alarm</div><div class="big">${esc(s.card)}</div></div>` : ''}
        <div class="glass cta"><img class="icon" src="${img('icon.png')}">
          <div><div class="cta-name">${esc(s.cta)}</div><div class="cta-sub">${esc(s.ctaSub || '')}</div></div></div>`;
    }
    return `${sky(p)}${body}<div class="grain"></div>`;
  },
};

// ---- paper: light text post (the plain "list on a light background" TikTok carousels) ------------------------
const paperLook = {
  css: `
:root{--ink:#16130F;--sub:#4A4339;--hot:#E4572E}
body{font-family:'TikTok Sans',sans-serif;color:var(--ink);background:#F3ECE1}
.paper{position:absolute;inset:0;background:radial-gradient(ellipse 80% 50% at 50% 30%,#FBF7F0,#F3ECE1 60%,#E9DFD0)}
.wrap{position:absolute;left:96px;right:96px;top:50%;transform:translateY(-55%)}
.k{display:inline-block;font-weight:700;font-size:34px;letter-spacing:.02em;background:var(--ink);color:#F3ECE1;padding:10px 22px;border-radius:12px;margin-bottom:40px}
.t{font-weight:800;font-size:92px;line-height:1.08;letter-spacing:-.025em;text-wrap:balance}
.t i{font-style:normal;color:var(--hot)}
.s{font-weight:600;font-size:46px;line-height:1.3;color:var(--sub);margin-top:36px;text-wrap:balance}
.time{font-weight:800;font-size:230px;line-height:.9;letter-spacing:-.05em;color:var(--hot)}
.time small{font-size:80px;letter-spacing:0}
.rule{height:6px;width:120px;background:var(--ink);border-radius:3px;margin:46px 0 40px}
.who{font-weight:800;font-size:72px;line-height:1.05;letter-spacing:-.02em}
.role{font-weight:600;font-size:40px;color:var(--sub);margin-top:10px}
.src{position:absolute;left:96px;right:96px;bottom:430px;font-weight:600;font-size:30px;color:#7A7064}
.app .wrap{top:150px;transform:none;text-align:center}
.app .t{font-size:76px}
.search{position:absolute;left:96px;right:96px;top:1360px;text-align:center;font-weight:800;font-size:54px;line-height:1.2;text-wrap:balance}
.search b{color:var(--hot)}`,
  slide(s) {
    let body;
    if (s.type === 'cover' || s.type === 'text') {
      body = `<div class="wrap">${s.kicker ? `<div class="k">${esc(s.kicker)}</div>` : ''}<div class="t">${accent(s.title)}</div>${s.sub ? `<div class="s">${esc(s.sub)}</div>` : ''}</div>`;
    } else if (s.type === 'person') {
      body = `<div class="wrap"><div class="time">${esc(s.time)}<small>${isHours(s) ? '' : ' am'}</small></div><div class="rule"></div>
        <div class="who">${esc(s.name)}</div><div class="role">${esc(s.role)}</div><div class="s" style="margin-top:30px">${esc(s.habit)}</div></div>
        ${s.source ? `<div class="src">Source: ${esc(s.source)}</div>` : ''}`;
    } else {
      body = `<div class="app"><div class="wrap"><div class="t">${accent(s.title)}</div>${s.sub ? `<div class="s" style="margin-top:20px">${esc(s.sub)}</div>` : ''}</div>
        ${phone('--pw:380px;left:350px;top:470px;box-shadow:0 0 0 3px rgba(255,255,255,.16) inset,0 40px 90px rgba(60,40,20,.35)')}
        <div class="search">${esc(s.ctaSub || '').replace(/“(.+?)”/, '“<b>$1</b>”')}</div></div>`;
    }
    return `<div class="paper"></div>${body}`;
  },
};

const looks = { photo: photoLook, sunrise: sunriseLook, paper: paperLook };

function slideHtml(look, s, p) {
  return `<!doctype html><html><head><meta charset="utf-8"><style>${fonts}
*{margin:0;box-sizing:border-box}body{width:1080px;height:1920px;overflow:hidden;position:relative}
${phoneCss}${look.css}</style></head><body>${look.slide(s, p)}</body></html>`;
}

(async () => {
  const browser = await chromium.launch({ executablePath: '/usr/bin/google-chrome', args: ['--font-render-hinting=none'] });
  const page = await browser.newPage({ viewport: { width: 1080, height: 1920 } });
  for (const show of shows) {
    if (only && show.id !== only) continue;
    const look = looks[show.look];
    if (!look) throw new Error(`${show.id}: unknown look "${show.look}"`);
    const dir = path.join(root, show.id);
    fs.rmSync(dir, { recursive: true, force: true });
    fs.mkdirSync(dir, { recursive: true });
    const files = [];
    for (const [i, s] of show.slides.entries()) {
      await page.setContent(slideHtml(look, s, i / (show.slides.length - 1)), { waitUntil: 'networkidle' });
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
    console.log(`${show.id} (${show.look}): ${files.length} slides + mp4`);
  }
  await browser.close();
})();
