#!/usr/bin/env node
// اختبار بصري: صور الجوال والتابلت والكمبيوتر × RTL/LTR + فحوص آلية (تمرير أفقي، أهداف لمس صغيرة،
// نصوص صغيرة، صور بلا alt، أزرار بلا اسم، حركة مع prefers-reduced-motion، أخطاء الكونسول، زمن التحميل).
// يستخدم Playwright المثبت مسبقًا (/opt/pw-browsers/chromium). لا يثبّت شيئًا.
// الاستعمال: node visual.cjs <url> [out-dir] [--dirs=rtl,ltr] [--paths=/,/login] [--compare=old-dir]
const fs = require('fs'), path = require('path');
let chromium;
try { ({ chromium } = require('playwright')); } catch { console.error('Playwright غير متاح'); process.exit(2); }

const args = process.argv.slice(2), opt = Object.fromEntries(args.filter(a => a.startsWith('--')).map(a => a.slice(2).split('=')));
const [base, out = 'ui-visual'] = args.filter(a => !a.startsWith('--'));
if (!base) { console.error('الاستعمال: node visual.cjs <url> [out-dir]'); process.exit(2); }
const VIEWS = [{ n: 'mobile', w: 390, h: 844, touch: true }, { n: 'tablet', w: 820, h: 1180, touch: true }, { n: 'desktop', w: 1440, h: 900 }];
const DIRS = (opt.dirs || 'rtl,ltr').split(','), PATHS = opt.paths ? opt.paths.split(',') : [''];
fs.mkdirSync(out, { recursive: true });

const proxy = process.env.HTTPS_PROXY || process.env.https_proxy;
const launch = {};
if (proxy && !/^(file:|http:\/\/(localhost|127\.))/.test(base)) launch.args = [`--proxy-server=${proxy}`];

(async () => {
  const browser = await chromium.launch(launch), report = [];
  for (const p of PATHS) for (const v of VIEWS) for (const dir of DIRS) {
    const ctx = await browser.newContext({ viewport: { width: v.w, height: v.h }, hasTouch: !!v.touch, isMobile: !!v.touch,
      deviceScaleFactor: 1, locale: dir === 'rtl' ? 'ar-SA' : 'en-US', reducedMotion: 'reduce', ignoreHTTPSErrors: true });
    const page = await ctx.newPage(), errors = [];
    page.on('pageerror', e => errors.push(String(e.message).slice(0, 160)));
    page.on('console', m => m.type() === 'error' && errors.push(m.text().slice(0, 160)));
    const url = p ? new URL(p, base).href : base, t0 = Date.now();
    let status = 0;
    try { const r = await page.goto(url, { waitUntil: 'networkidle', timeout: 45000 }); status = r ? r.status() : 0; }
    catch (e) { errors.push('تحميل: ' + e.message.slice(0, 120)); }
    const loadMs = Date.now() - t0;
    // إجبار الاتجاه فقط إن لم تكن الصفحة تحدده بنفسها للغة المطلوبة (لا يغيّر ملفات المشروع)
    const pageDir = await page.evaluate(() => document.documentElement.getAttribute('dir') || getComputedStyle(document.documentElement).direction).catch(() => '');
    if (pageDir !== dir) await page.evaluate(d => { document.documentElement.setAttribute('dir', d); }, dir).catch(() => {});
    const m = await page.evaluate(({ touch }) => {
      const de = document.documentElement, vis = el => { const r = el.getBoundingClientRect(), s = getComputedStyle(el); return r.width > 0 && r.height > 0 && s.visibility !== 'hidden' && s.display !== 'none'; };
      const inter = [...document.querySelectorAll('a,button,input,select,textarea,[role=button],[tabindex]:not([tabindex="-1"])')].filter(vis);
      const small = touch ? inter.filter(el => { const r = el.getBoundingClientRect(); return r.width < 24 || r.height < 24; }).length : 0;
      const tiny = [...document.querySelectorAll('p,span,a,li,td,label,button,small')].filter(el => vis(el) && el.textContent.trim() && parseFloat(getComputedStyle(el).fontSize) < 12).length;
      const noAlt = [...document.images].filter(i => vis(i) && !i.hasAttribute('alt')).length;
      const noName = inter.filter(el => ['A', 'BUTTON'].includes(el.tagName) && !(el.textContent.trim() || el.getAttribute('aria-label') || el.getAttribute('title') || el.querySelector('img[alt]'))).length;
      const moving = document.getAnimations ? document.getAnimations().filter(a => a.playState === 'running' && (a.effect?.getTiming().iterations === Infinity)).length : 0;
      const fonts = [...new Set([...document.querySelectorAll('body,h1,h2,h3,p,button')].map(e => getComputedStyle(e).fontFamily.split(',')[0].trim()))];
      return { overflowX: de.scrollWidth - de.clientWidth, interactive: inter.length, smallTargets: small, tinyText: tiny,
        imgNoAlt: noAlt, unnamedControls: noName, infiniteAnimsWithReducedMotion: moving, fonts, lang: de.lang, title: document.title };
    }, { touch: !!v.touch }).catch(e => ({ error: e.message }));
    const slug = (p.replace(/[^\w]+/g, '_') || 'root').replace(/^_|_$/g, '') || 'root', file = `${slug}-${v.n}-${dir}.png`;
    await page.screenshot({ path: path.join(out, file), fullPage: true }).catch(() => {});
    const issues = [];
    if (status >= 400 || (!status && !base.startsWith('file:'))) issues.push(`حالة HTTP ${status}`);
    if (m.overflowX > 1) issues.push(`تمرير أفقي ${m.overflowX}px`);
    if (m.smallTargets) issues.push(`${m.smallTargets} هدف لمس أصغر من 24px`);
    if (m.tinyText) issues.push(`${m.tinyText} نص أصغر من 12px`);
    if (m.imgNoAlt) issues.push(`${m.imgNoAlt} صورة بلا alt`);
    if (m.unnamedControls) issues.push(`${m.unnamedControls} زر/رابط بلا اسم`);
    if (m.infiniteAnimsWithReducedMotion) issues.push(`${m.infiniteAnimsWithReducedMotion} حركة لا نهائية رغم reduce`);
    if (m.fonts && m.fonts.length > 3) issues.push(`خطوط كثيرة: ${m.fonts.join(' | ')}`);
    if (errors.length) issues.push(`${errors.length} خطأ كونسول`);
    if (loadMs > 5000) issues.push(`تحميل بطيء ${loadMs}ms`);
    report.push({ path: p, view: v.n, dir, status, loadMs, file, metrics: m, errors: errors.slice(0, 5), issues });
    await ctx.close();
  }
  await browser.close();
  // مقارنة اختيارية مع صور سابقة (قبل/بعد) بالحجم فقط إن لم تتوفر مكتبة pixelmatch
  if (opt.compare) for (const r of report) {
    const old = path.join(opt.compare, r.file);
    if (fs.existsSync(old)) { const a = fs.statSync(old).size, b = fs.statSync(path.join(out, r.file)).size; r.compare = { oldBytes: a, newBytes: b, changedPct: Math.round(Math.abs(a - b) / Math.max(a, 1) * 100) }; }
  }
  fs.writeFileSync(path.join(out, 'report.json'), JSON.stringify(report, null, 1));
  const md = ['# التقرير البصري', `الرابط: ${base}`, '', '| الصفحة | الجهاز | الاتجاه | الحالة | زمن | الملاحظات |', '|---|---|---|---|---|---|',
    ...report.map(r => `| ${r.path || '/'} | ${r.view} | ${r.dir} | ${r.status} | ${r.loadMs}ms | ${r.issues.join('، ') || '✓'} |`)];
  fs.writeFileSync(path.join(out, 'report.md'), md.join('\n') + '\n');
  console.log(md.join('\n'));
  process.exit(report.some(r => r.issues.length) ? 3 : 0);
})().catch(e => { console.error(e); process.exit(1); });
