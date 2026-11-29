# دليل أدوات الواجهات المعتمدة (فحص 2026-11-29)

| الأداة | الحالة | الترخيص | النشاط | تكامل Claude Code | الإصدار المثبت | أين يُثبّت |
|---|---|---|---|---|---|---|
| shadcn/ui | ✅ معتمد | MIT | commit 2026-11-25 | مهارة رسمية `shadcn` ✅ مرتبطة + MCP رسمي في الـ CLI | `shadcn@4.23.1`، مهارة @0e5b2e6 | داخل المشروع |
| Magic UI | ✅ معتمد | MIT | 2026-11-28 | مهارة رسمية `magic-ui` ✅ مرتبطة + MCP `@magicuidesign/mcp@2.1.1` | مهارة @1278d87 | داخل المشروع |
| Motion Primitives | ✅ معتمد | MIT | 2026-09-28 | عبر shadcn registry فقط | registry `motion-primitives.com/c/<name>.json` | داخل المشروع |
| Motion | ✅ معتمد | MIT | 14.14.0 (2026-11-13) | مهارتا `motion-animate` و`motion-css-spring` ✅ مرتبطتان؛ MCP المجاني يحتاج motion.dev (محجوب في Default) | `motion@14.14.0`، AI Kit @293de53 | داخل المشروع |
| Impeccable | ✅ معتمد | Apache-2.0 | 4.12.0 (2026-11-28) | مهارة `/impeccable` ✅ مرتبطة؛ المحرك الآلي في CI فقط | مهارة @89dd7ea | المهارة عالميًا |
| Playwright | ✅ معتمد | Apache-2.0 | 1.65.1 | مثبت مسبقًا + `scripts/visual.cjs` ✅ | المثبت في الحاوية | لا تثبيت |
| React Bits | ⚠️ مشروط | MIT + Commons Clause | 2026-11-28 | عبر shadcn MCP/registry `@react-bits` | registry | داخل المشروع، مؤثر واحد |
| Aceternity UI | ⚠️ مشروط | مجاني + Pro مدفوع، لا مستودع عام، الترخيص لم يُقرأ (النطاق محجوب) | غير متحقق | لا تكامل رسمي متحقق | — | بعد مراجعة الترخيص |
| UI Moments | 📚 مرجع | MIT (+تراخيص الأمثلة) | 2026-11-28 | لا | @a82d469 | لا يُثبّت |

## المستبعد وسببه
- Motion+ وMotionScore وAceternity Pro: اشتراكات مدفوعة.
- حزمة npm `react-bits`: مشروع آخر بالاسم نفسه (2022).
- `magicui-cli`: قديم (2024) واستُبدل.
- `@21st-dev/magic`: يحتاج مفتاح API ويكرر shadcn MCP.
- تثبيت أي مكتبة مكونات عالميًا: يكرر الاعتماديات، فالمكونات تُنسخ داخل كل مشروع.

## نتائج اكتشاف المشاريع (قراءة فقط، 2026-11-29)
| المشروع | التقنيات | المعتمد | غير المتوافق |
|---|---|---|---|
| «تربح» alaoufi/Trbhh | Next 16.3 + React 19 + Tailwind 3 + cva + lucide، ومكونات `components/ui` بلا components.json، وPlaywright 1.49.1 | shadcn (بعد `shadcn info`، دون استبدال الموجود)، Magic UI أو Motion Primitives، Motion؛ ومشروطًا React Bits وAceternity | — |
| «أكلات جدتنا» alaoufi/aser | Next 16.4 + React 19 بلا Tailwind، وPlaywright 1.65.0 | Motion، وReact Bits بنكهة CSS (مشروط) | shadcn وMagic UI وMotion Primitives وAceternity (تحتاج Tailwind، وإدخاله قرار للمالك) |
| «أي خدمة» alaoufi/aykdmah | client: Vite 7 + React 18 + Tailwind 3 + i18next + PWA، وserver: Express، وCSP `'self'` | shadcn (`init --rtl`)، Magic UI أو Motion Primitives، Motion؛ ومشروطًا React Bits وAceternity | — |
| «خطوة» alaoufi/khatwa-learning | Node بلا إطار، SSR، وCSP `script-src 'self'`، وTabulator وEventCalendar وECharts (من الذاكرة؛ المستودع خاص ولم يُسمح بقراءته من هذه الجلسة) | CSS أولًا، وMotion بنسخة JS خالصة تُخدم محليًا عند الحاجة، وأنماط UI Moments | كل مكتبات React (shadcn وMagic UI وMotion Primitives وReact Bits وAceternity) |
