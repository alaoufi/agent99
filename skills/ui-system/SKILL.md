---
name: ui-system
description: منظومة أدوات التصميم والواجهات UI/UX المشتركة لكل المشاريع — تكتشف إطار المشروع وتقنياته ثم تختار المتوافق فقط من السجل (shadcn/ui، Magic UI، Motion Primitives، Motion، React Bits، Aceternity، UI Moments، Impeccable، Playwright) وتمنع التثبيت المكرر، مع فحص جودة واختبار بصري للجوال والتابلت والكمبيوتر وRTL/LTR. استخدمها قبل أي تصميم أو تحسين واجهة أو إضافة مكتبة واجهة أو حركة في أي مشروع، وعند طلب مراجعة تصميم أو اختبار بصري.
---

# منظومة الواجهات (ui-system)

السجل: `registry.json` (الإصدارات مثبتة). الدليل: `TOOLS.md`. البرومبتات الجاهزة: `PROJECT_PROMPTS.md`.
المسار هنا: `~/.claude/skills/ui-system` (يثبّته install.sh من agent99).

## 1) اكتشف قبل أن تختار (إلزامي)
```bash
python3 ~/.claude/skills/ui-system/scripts/detect.py .        # تقرير عربي
python3 ~/.claude/skills/ui-system/scripts/detect.py . --json # للأتمتة
```
يقرأ كل package.json وcomponents.json وCSP وdir/i18n، ويُخرج: معتمد / مشروط / غير متوافق / تكرار يجب حله.
**لا تثبّت شيئًا خارج قسم «معتمد» أو «مشروط»، ولا تتجاوز قسم «تكرار».**

## 2) سياسة الاختيار
| الوظيفة | الأداة | الشرط |
|---|---|---|
| المكونات الأساسية | shadcn/ui (`npx shadcn@4.23.1 …`، مع `--rtl`) | React ≥18 + Tailwind، ولا مكتبة مكونات أساسية أخرى |
| حركات المكونات | Magic UI **أو** Motion Primitives (واحدة لكل وظيفة) | React + Tailwind |
| مؤثرات خاصة | React Bits أو Aceternity | حاجة حقيقية فقط (Hero/هبوط)، لا لوحات إدارة؛ Aceternity بعد مراجعة الترخيص |
| محرك الحركة | Motion `motion@14.14.0` (`motion/react` أو JS خالص) | فقط حين لا تكفي CSS |
| مراجعة التصميم | `/impeccable critique` ثم `/impeccable audit` و`polish` | كل مشروع |
| الاختبار البصري | Playwright (المثبت مسبقًا) عبر `scripts/visual.cjs` | كل مشروع |
| مصدر إضافي | UI Moments (أنماط HTML/CSS) | خصوصًا المشاريع بلا React |

قواعد ثابتة: لا مكتبتين لوظيفة واحدة (`one_per_function` في السجل)، ولا حركة للزخرفة، ولا CDN مع CSP `'self'`، ولا اشتراك مدفوع (Motion+، Aceternity Pro) دون إذن المالك، ولا نسخ مكتبات عالميًا: المكونات تُضاف داخل المشروع في جلسته الرسمية.

## 3) استدعاء المهارات (بالاسم وبهذا الترتيب)
1. `ui-ux-pro-max`: الرموز والألوان والخطوط والإرشادات حسب نوع المنتج.
2. `frontend-design`: البناء بتصميم غير قالبي.
3. حسب الاكتشاف: `shadcn` (مع components.json)، `magic-ui`، `motion-animate` / `motion-css-spring` للحركة.
4. `impeccable` للنقد والتدقيق والتلميع.
5. `dheeban-toolbox`: axe وLighthouse والأحجام.
6. نصوص الواجهة: `copywriting` ثم `copy-editing`.

## 4) آلية العمل على أي مشروع
1. افحص الواجهة: `node ~/.claude/skills/ui-system/scripts/visual.cjs <url> ui-before`.
2. حدد نقاط الضعف من التقرير ومن `/impeccable critique`.
3. ابحث عن المكوّن المناسب من «معتمد» فقط (shadcn MCP أو registry).
4. اقترح تحسينات ذات قيمة (قيمة للمستخدم، لا زخرفة).
5. نفّذ المتوافق.
6. اختبر الجوال والتابلت والكمبيوتر وRTL وLTR: `visual.cjs <url> ui-after --compare=ui-before`.
7. قارن الصور قبل/بعد واعرضها على المالك.
8. أصلح كل ملاحظة قبل الإغلاق (المخرج ≠ 0 يعني ملاحظات).

## 5) معايير الجودة العشرة (قائمة الإغلاق)
1. حديث غير قالبي (impeccable: لا «AI slop»). 2. العربية والإنجليزية وRTL/LTR (خصائص منطقية `margin-inline`، `dir` على `<html>`). 3. متجاوب 390/820/1440 بلا تمرير أفقي. 4. قوائم واضحة وأهداف لمس ≥24px (المفضل 44). 5. حركات 150–300ms ومع `prefers-reduced-motion` تتوقف. 6. حالات تحميل وفراغ وخطأ ونجاح لكل إجراء. 7. ≤3 خطوط ومقياس مسافات وألوان من رموز موحدة. 8. سرعة: Lighthouse أداء ≥90 جوال، ولا مكتبة حركة لما تكفيه CSS. 9. الوصولية: axe بلا أخطاء حرجة، تباين AA، تركيز ظاهر. 10. هوية المشروع: الرموز والشعار والنبرة الموجودة تتقدم على أي مكتبة.

## 6) منع التكرار (قبل أي `npm i` أو `shadcn add`)
- شغّل detect.py؛ أي بند في «تكرار» يُحل أولًا ولا يُضاف ثالث.
- `framer-motion` و`motion` حزمة واحدة: أبقِ واحدة.
- لا تضف Playwright بإصدار ثانٍ؛ استخدم نسخة المشروع أو المثبت مسبقًا.
- راقب الحجم: `dheeban-toolbox` (size-limit/weight) قبل وبعد.

## 7) المحرك الآلي لـ Impeccable
`npx impeccable@4.12.0 detect` يشغّل ثنائيًا منزّلًا: المصنِّف يمنعه في الحاوية. شغّله في GitHub Actions للمشروع (بموافقة المالك) بـ `--sarif`، أو اكتفِ بالمهارة `/impeccable` يدويًا.
