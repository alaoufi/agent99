# برومبتات جاهزة: يلصقها المالك في جلسة المشروع الرسمية عند الرغبة

> هذه الجلسة لم تعدّل أي مشروع. كل برومبت يخص مشروعه فقط.

## البرومبت العام (يصلح لأي مشروع)
```
طبّق منظومة الواجهات ui-system على هذا المشروع فقط:
1. أنشئ نقطة تراجع (فرع backup/<التاريخ>-before-ui-system) واذكرها.
2. شغّل: python3 ~/.claude/skills/ui-system/scripts/detect.py .  والتزم بأقسامه (معتمد/مشروط/غير متوافق/تكرار). إن لم يوجد الملف فأرفق alaoufi/agent99 للقراءة وشغّل install.sh.
3. صوّر الوضع الحالي: node ~/.claude/skills/ui-system/scripts/visual.cjs <رابط التشغيل المحلي> ui-before
4. استخدم بالاسم: ui-ux-pro-max ثم frontend-design ثم impeccable (critique ثم audit) ثم dheeban-toolbox (axe وLighthouse).
5. اكتب قائمة نقاط ضعف مرتبة حسب القيمة، واقترح التحسينات، وانتظر موافقتي قبل تثبيت أي حزمة.
6. نفّذ المتوافق فقط، بلا مكتبتين لوظيفة واحدة، بلا حركة للزخرفة، مع احترام prefers-reduced-motion، والنصوص الظاهرة في نصوص لوحة الإدارة.
7. اختبر الجوال والتابلت والكمبيوتر وRTL وLTR: visual.cjs <الرابط> ui-after --compare=ui-before ، وأرسل لي الصور قبل/بعد.
8. أصلح كل ملاحظة قبل الإغلاق، ثم شغّل اختبارات المشروع، ولا تدفع عند أي فشل.
```

## «تربح» (alaoufi/Trbhh)
```
مشروع «تربح» فقط. نفّذ البرومبت العام لـ ui-system مع:
- المشروع Next 16 + React 19 + Tailwind 3 وفيه مكونات بنمط shadcn في src/components/ui بلا components.json: شغّل npx shadcn@4.23.1 info أولًا، ولا تستبدل المكونات الموجودة؛ أضف components.json متوافقًا (tailwind v3، rtl) فقط بموافقتي.
- الحركة: Magic UI أو Motion Primitives لكل وظيفة (لا الاثنتان)، وMotion محرك واحد فقط.
- React Bits/Aceternity لمؤثر واحد في الصفحة الرئيسية فقط إن كان له قيمة واضحة.
- Playwright: استخدم نسخة المشروع 1.49.1 ولا تضف إصدارًا ثانيًا.
```

## «أكلات جدتنا» (alaoufi/aser)
```
مشروع «أكلات جدتنا» فقط. نفّذ البرومبت العام لـ ui-system مع:
- المشروع Next 16 + React 19 بلا Tailwind: لا تُدخل Tailwind ولا shadcn ولا Magic UI ولا Motion Primitives ولا Aceternity إلا بقرار صريح مني.
- ابنِ على CSS الحالي ورموز اتجاه «المائدة». الحركة بـ CSS أولًا ثم motion/react عند حاجة حقيقية.
- React Bits مسموح لمؤثر واحد بنكهة CSS (TS-CSS) فقط إن كان له قيمة.
- Playwright: نسخة المشروع 1.65.0.
```

## «أي خدمة» (alaoufi/aykdmah)
```
مشروع «أي خدمة» فقط. نفّذ البرومبت العام لـ ui-system داخل client/ مع:
- Vite 7 + React 18 + Tailwind 3 + i18next: shadcn مناسب بـ npx shadcn@4.23.1 init --rtl داخل client/ بعد موافقتي، ومكون مكون حسب الحاجة.
- CSP 'self': لا CDN ولا سكربتات inline؛ كل شيء يُبنى بـ Vite.
- اختبر بالعربية والإنجليزية (i18next) وRTL/LTR وPWA على الجوال.
- Playwright: نسخة المشروع الموجودة في الجذر.
```

## «خطوة» (alaoufi/khatwa-learning)
```
مشروع «خطوة» فقط. نفّذ البرومبت العام لـ ui-system مع:
- المشروع Node بلا إطار وصفحات SSR وCSP script-src 'self': ممنوع shadcn وMagic UI وMotion Primitives وReact Bits وAceternity (كلها React).
- الحركات CSS أولًا؛ وإن احتجت محركًا فـ motion@14.14.0 بنسخة JS خالصة تُخدم من ملفات المشروع (لا CDN).
- استعن بأنماط UI Moments (HTML/CSS مستقلة) نمطًا واحدًا لكل حاجة، مع ذكر ترخيصه.
- لا تكرر ما يؤديه Tabulator وEventCalendar وECharts.
```
