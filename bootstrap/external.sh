#!/usr/bin/env bash
# مهارات خارجية مفتوحة المصدر يثبّتها ذيبان على مستوى المستخدم (مثبّتة على commit محدد للأمان).
# تحديثها: غيّر الـSHA بعد مراجعة التغييرات. لا تفشل التثبيت أبدًا عند انقطاع الشبكة.
CL="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"; T=$(mktemp -d)
fetch() { # repo sha subdir
  git -C "$T" init -q "$2" 2>/dev/null && git -C "$T/$2" fetch -q --depth 1 "https://github.com/$1" "$2" 2>/dev/null \
    && git -C "$T/$2" checkout -q FETCH_HEAD 2>/dev/null && echo "$T/$2/$3"; }
# 1) frontend-design من Anthropic (MIT/Apache) — تصاميم واجهات احترافية
# مفعّلة كإضافة في حساب claude.ai منذ 2026-11-26؛ لا تثبيت مزدوج
# S=$(fetch anthropics/claude-plugins-official 6985b2d88dc08b4a0d202f5f0301f02e360b9cb1 plugins/frontend-design/skills) && cp -R "$S"/. "$CL/skills/"
# 2) Marketing Skills لـ Corey Haines (MIT) — 53 مهارة تسويق
S=$(fetch coreyhaines31/marketingskills 8fd2fcade2fd6629026e9dfe6d133b55b36968b9 skills) && cp -R "$S"/. "$CL/skills/"
# 3) canvas-design من Anthropic (Apache-2.0) — ملصقات وتصاميم ثابتة PNG/PDF للتسويق
S=$(fetch anthropics/skills e4bb5d960d87126ff3b3a8af1a104b7db67560ba skills/canvas-design) && mkdir -p "$CL/skills/canvas-design" && cp -R "$S"/. "$CL/skills/canvas-design/"
# 4) منظومة الواجهات (skills/ui-system/registry.json) — مهارات رسمية خفيفة، المكتبات نفسها تُثبّت داخل المشروع فقط
# shadcn/ui (MIT): مهارة رسمية؛ تعمل فقط في مشروع فيه components.json
S=$(fetch shadcn-ui/ui 0e5b2e621a9ee4cf6a604bbe6c5c0d5b70561eb4 skills/shadcn) && mkdir -p "$CL/skills/shadcn" && cp -R "$S"/. "$CL/skills/shadcn/"
# Magic UI (MIT): مهارة رسمية لمشاريع React/Next
S=$(fetch magicuidesign/magicui 1278d872938a718a27fd026da314f3c0f48d85e6 skills/magic-ui) && mkdir -p "$CL/skills/magic-ui" && cp -R "$S"/. "$CL/skills/magic-ui/"
# Impeccable 4.12.0 (Apache-2.0): مراجعة ونقد التصميم /impeccable
S=$(fetch pbakaus/impeccable 89dd7ea1627fa5a68fc528212293fa9e46ee8972 plugin/skills/impeccable) && mkdir -p "$CL/skills/impeccable" && cp -R "$S"/. "$CL/skills/impeccable/"
# Motion AI Kit (MIT): المهارتان المجانيتان المستقلتان عن MCP فقط
S=$(fetch motiondivision/ai-kit 293de53a125d2f1626a5a315fe33d99b0b5349a6 skills) && for k in animate css-spring; do mkdir -p "$CL/skills/motion-$k" && cp -R "$S/$k"/. "$CL/skills/motion-$k/" && sed -i "s/^name: $k\$/name: motion-$k/" "$CL/skills/motion-$k/SKILL.md"; done
rm -rf "$T"; echo "ذيبان: المهارات الخارجية ثُبّتت في $CL/skills"
