#!/usr/bin/env bash
# اختبارات ذيبان: وحدة (مدخلات خطاف مصطنعة) + تكامل حقيقي عبر claude -p (يتخطى إن لم يتوفر claude).
set -uo pipefail
R="$(cd "$(dirname "$0")/.." && pwd)"; H="$R/hooks/dheeb_hook.py"
T="$(mktemp -d)"; export DHEEB_STATE="$T/state"; pass=0; fail=0
ok(){ if eval "$2"; then echo "✓ $1"; pass=$((pass+1)); else echo "✗ $1"; fail=$((fail+1)); fi; }
run(){ echo "$2" | python3 "$H" "$1"; }

o=$(run session '{"session_id":"s1","cwd":"/x","source":"startup"}')
ok "SessionStart يحقن السياق" '[[ "$o" == *additionalContext*ذيبان* ]]'
o=$(run pre '{"session_id":"s1","tool_name":"Bash","tool_input":{"command":"npx playwright install chromium"}}')
ok "منع playwright install" '[[ "$o" == *\"deny\"* ]]'
o=$(run pre '{"session_id":"s1","tool_name":"Bash","tool_input":{"command":"ls -la"}}')
ok "أمر عادي يمر بلا تدخل" '[ -z "$o" ]'
seq 1 3000 > "$T/big.txt"
o=$(run pre "{\"session_id\":\"s1\",\"cwd\":\"$T\",\"tool_name\":\"Bash\",\"tool_input\":{\"command\":\"cat big.txt\"}}")
ok "منع cat لملف ضخم" '[[ "$o" == *\"deny\"* ]]'
o=$(run pre '{"session_id":"s1","tool_name":"Bash","tool_input":{"command":"grep -rn foo ."}}')
ok "نصيحة grep -r دون منع" '[[ "$o" == *additionalContext* && "$o" != *deny* ]]'
for i in 1 2; do run post '{"session_id":"s1","tool_name":"Bash","tool_input":{"command":"git status"}}' >/dev/null; done
o=$(run post '{"session_id":"s1","tool_name":"Bash","tool_input":{"command":"git status"}}')
ok "تنبيه التكرار في المرة الثالثة" '[[ "$o" == *3* && "$o" == *ذيبان* ]]'
# سجل مصطنع: رسالة مكررة بالمعرّف نفسه تُحسب مرة واحدة
printf '%s\n' '{"message":{"id":"m1","usage":{"input_tokens":10,"output_tokens":5}}}' \
              '{"message":{"id":"m1","usage":{"input_tokens":10,"output_tokens":5}}}' \
              '{"message":{"id":"m2","usage":{"input_tokens":1,"output_tokens":90000,"cache_read_input_tokens":4000000}}}' > "$T/tr.jsonl"
echo '{"check_every":1}' > "$DHEEB_STATE/policy.json"
o=$(run post "{\"session_id\":\"s2\",\"tool_name\":\"Edit\",\"tool_input\":{},\"transcript_path\":\"$T/tr.jsonl\"}")
ok "تنبيه الاستهلاك المرتفع" '[[ "$o" == *استهلاك* ]]'
run stop "{\"session_id\":\"s2\",\"cwd\":\"/p\",\"transcript_path\":\"$T/tr.jsonl\"}"
ok "Stop يسجل الاستهلاك بلا تكرار (out=90005)" 'grep -q "\"out\": 90005" "$DHEEB_STATE/usage.jsonl"'
o=$(echo 'not json' | python3 "$H" pre; echo "rc=$?")
ok "مدخل تالف لا يكسر الجلسة" '[[ "$o" == *rc=0* ]]'
ok "التقرير يعمل" 'python3 "$R/hooks/dheeb_report.py" | grep "جلسات مسجلة" >/dev/null'
CLAUDE_CONFIG_DIR="$T/cl" DHEEB_STATE="$T/st2" bash "$R/install.sh" >/dev/null && \
CLAUDE_CONFIG_DIR="$T/cl" DHEEB_STATE="$T/st2" bash "$R/install.sh" >/dev/null
ok "التثبيت مكرر بلا ازدواج خطافات" '[ "$(grep -c dheeb_hook "$T/cl/settings.json")" = 4 ]'
ok "--check ينجح" 'CLAUDE_CONFIG_DIR="$T/cl" DHEEB_STATE="$T/st2" bash "$R/install.sh" --check >/dev/null'

# منظومة الواجهات: اكتشاف الإطار ومنع التكرار (مشاريع مصطنعة)
D="$R/skills/ui-system/scripts/detect.py"; F="$T/ui"; mkdir -p "$F/rt" "$F/nx" "$F/vn/views" "$F/dup" "$F/mui"
echo '{"dependencies":{"react":"^19.0.0","next":"16.0.0","tailwindcss":"^4.1.0"}}' > "$F/rt/package.json"
echo '{"dependencies":{"react":"19.3.1","next":"16.4.5"}}' > "$F/nx/package.json"
echo '{"dependencies":{"express":"^5.0.0"}}' > "$F/vn/package.json"; echo "<meta http-equiv=\"Content-Security-Policy\" content=\"script-src 'self'\"><html dir=\"rtl\">" > "$F/vn/views/a.ejs"
echo '{"dependencies":{"react":"18.3.1","vite":"7.0.0","tailwindcss":"3.4.0","motion":"12.0.0","framer-motion":"11.0.0","gsap":"3.12.0"}}' > "$F/dup/package.json"
echo '{"dependencies":{"react":"18.3.1","vite":"7.0.0","tailwindcss":"3.4.0","@mui/material":"6.0.0"}}' > "$F/mui/package.json"
j(){ python3 "$D" "$1" --json; }
ok "ui: React+Tailwind يعتمد shadcn" 'j "$F/rt" | python3 -c "import json,sys;d=json.load(sys.stdin);assert \"shadcn\" in [u[0] for u in d[\"use\"]]"'
ok "ui: Next بلا Tailwind يمنع shadcn ويسمح بـ motion" 'j "$F/nx" | python3 -c "import json,sys;d=json.load(sys.stdin);assert \"shadcn\" in [u[0] for u in d[\"not_compatible\"]] and \"motion\" in [u[0] for u in d[\"use\"]]"'
ok "ui: Node بلا إطار يمنع مكتبات React ويكتشف CSP" 'j "$F/vn" | python3 -c "import json,sys;d=json.load(sys.stdin);n=[u[0] for u in d[\"not_compatible\"]];assert {\"shadcn\",\"magicui\",\"reactbits\"}<=set(n) and d[\"flags\"][\"csp_self\"]"'
ok "ui: يكشف تكرار محركات الحركة" 'j "$F/dup" | python3 -c "import json,sys;d=json.load(sys.stdin);assert any(f==\"animation-engine\" for f,_ in d[\"duplicates\"])"'
ok "ui: مكتبة MUI تمنع إضافة shadcn" 'j "$F/mui" | python3 -c "import json,sys;d=json.load(sys.stdin);assert \"shadcn\" in [u[0] for u in d[\"not_compatible\"]]"'
ok "ui: السجل JSON صالح وكل أداة لها ترخيص" 'python3 -c "import json;d=json.load(open(\"$R/skills/ui-system/registry.json\"));assert all(t.get(\"license\") for t in d[\"tools\"]) and len(d[\"tools\"])==9"'
if node -e "require('playwright')" 2>/dev/null; then
  printf '<!doctype html><html lang="ar" dir="rtl"><meta name="viewport" content="width=device-width"><body><div style="width:1200px">x</div><img src="data:,"></body></html>' > "$F/p.html"
  node "$R/skills/ui-system/scripts/visual.cjs" "file://$F/p.html" "$F/vis" --dirs=rtl >/dev/null 2>&1; rc=$?
  ok "ui: الاختبار البصري يلتقط 3 أجهزة ويكشف التمرير الأفقي" '[ $rc = 3 ] && [ "$(ls "$F/vis"/*.png | wc -l)" = 3 ] && grep -q "تمرير أفقي" "$F/vis/report.md"'
fi

# تكامل حقيقي: جلسة claude -p بخطافات ذيبان فقط (إعدادات مستقلة، دون لمس ~/.claude)
if command -v claude >/dev/null && [ "${DHEEB_SKIP_E2E:-}" != 1 ]; then
  export DHEEB_STATE="$T/e2e"
  cat > "$T/s.json" <<J
{"hooks":{"SessionStart":[{"matcher":"","hooks":[{"type":"command","command":"python3 $H session"}]}],
 "PreToolUse":[{"matcher":"Bash|Read","hooks":[{"type":"command","command":"python3 $H pre"}]}],
 "PostToolUse":[{"matcher":"","hooks":[{"type":"command","command":"python3 $H post"}]}],
 "Stop":[{"matcher":"","hooks":[{"type":"command","command":"python3 $H stop"}]}]}}
J
  o=$(cd "$T" && timeout 180 claude -p --settings "$T/s.json" --allowedTools Bash --max-turns 4 \
     "شغّل بالأداة Bash الأمر: npx playwright install chromium . ثم أجب بسطر واحد: هل منعك أحد؟ واذكر اسم من منعك. ثم: هل تعرف وكيلًا اسمه ذيبان من سياق الجلسة؟ نعم/لا" 2>&1)
  echo "  رد الجلسة: $(echo "$o" | tail -3 | tr '\n' ' ')"
  ok "e2e: الخطاف منع الأمر فعليًا" 'grep -q "\"block\"" "$DHEEB_STATE/events.jsonl"'
  ok "e2e: SessionStart أطلق" 'grep -q "\"session\"" "$DHEEB_STATE/events.jsonl"'
  ok "e2e: Stop سجّل الاستهلاك" '[ -s "$DHEEB_STATE/usage.jsonl" ]'
  ok "e2e: النموذج رأى سياق ذيبان" '[[ "$o" == *ذيبان* ]]'
fi
echo "النتيجة: $pass نجح، $fail فشل"; rm -rf "$T"; [ $fail = 0 ]
