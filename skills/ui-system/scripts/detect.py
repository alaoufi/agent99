#!/usr/bin/env python3
"""اكتشاف إطار المشروع وتقنياته، ثم اختيار أدوات الواجهة المتوافقة من registry.json ومنع التكرار.
قراءة فقط: لا يثبّت ولا يعدّل شيئًا.
الاستعمال: python3 detect.py <مجلد المشروع> [--json]
"""
import json, os, re, sys

HERE = os.path.dirname(os.path.abspath(__file__))
REG = json.load(open(os.path.join(HERE, "..", "registry.json"), encoding="utf-8"))
SKIP = {"node_modules", ".git", "dist", "build", ".next", "out", "coverage", "vendor", ".venv", "venv", "ios", "android"}
ALIASES = {"@playwright/test": "playwright", "framer-motion": "motion"}  # الاسم القديم للحزمة نفسها


def walk(root, maxdepth=3):
    root = os.path.abspath(root)
    for d, dirs, files in os.walk(root):
        depth = d[len(root):].count(os.sep)
        dirs[:] = [x for x in dirs if x not in SKIP and not x.startswith(".")] if depth < maxdepth else []
        yield d, files


def major(v):
    m = re.search(r"(\d+)", v or "")
    return int(m.group(1)) if m else None


def read(p, n=200_000):
    try:
        return open(p, encoding="utf-8", errors="ignore").read(n)
    except OSError:
        return ""


def analyse_pkg(path):
    try:
        d = json.load(open(path, encoding="utf-8"))
    except Exception:
        return None
    deps = {**d.get("dependencies", {}), **d.get("devDependencies", {}), **d.get("peerDependencies", {})}
    has = lambda *n: any(x in deps for x in n)
    fw = "node"
    if has("next"): fw = "next"
    elif has("nuxt"): fw = "nuxt"
    elif has("@remix-run/react", "@react-router/dev"): fw = "remix"
    elif has("astro"): fw = "astro-react" if has("react") else "astro"
    elif has("@angular/core"): fw = "angular"
    elif has("svelte", "@sveltejs/kit"): fw = "svelte"
    elif has("vue"): fw = "vue"
    elif has("react-native", "expo"): fw = "react-native"
    elif has("react") and has("vite"): fw = "vite-react"
    elif has("react"): fw = "react"
    elif has("vite"): fw = "vite"
    return {"path": path, "framework": fw, "react": major(deps.get("react")),
            "tailwind": major(deps.get("tailwindcss")), "deps": deps,
            "server": [x for x in ("express", "fastify", "koa", "hono", "@nestjs/core") if x in deps]}


def scan(root):
    pkgs, flags = [], {"components_json": [], "csp_self": False, "rtl": False, "i18n": False,
                       "python": False, "php": False, "html_pages": 0, "shadcn_like": False}
    for d, files in walk(root):
        rel = os.path.relpath(d, root)
        if "package.json" in files:
            a = analyse_pkg(os.path.join(d, "package.json"))
            if a: a["dir"] = rel; pkgs.append(a)
        if "components.json" in files: flags["components_json"].append(rel)
        if os.path.basename(d) == "ui" and os.path.basename(os.path.dirname(d)) == "components": flags["shadcn_like"] = True
        if {"requirements.txt", "pyproject.toml", "manage.py"} & set(files): flags["python"] = True
        if "composer.json" in files: flags["php"] = True
        for f in files:
            if f.endswith((".html", ".ejs", ".hbs", ".njk", ".jsx", ".tsx", ".js", ".mjs", ".ts", ".vue", ".svelte", ".py", ".php")):
                if f.endswith((".html", ".ejs", ".hbs", ".njk")): flags["html_pages"] += 1
                t = read(os.path.join(d, f), 60_000)
                if re.search(r"script-src[^;\"']*'self'", t) and "unsafe-inline" not in t.split("script-src", 1)[-1][:120]:
                    flags["csp_self"] = True
                if re.search(r"""dir\s*[=:]\s*[{"'`]*\s*["'`]?rtl""", t): flags["rtl"] = True
    alldeps = {}
    for p in pkgs: alldeps.update(p["deps"])
    flags["i18n"] = any(x in alldeps for x in ("i18next", "react-i18next", "next-intl", "next-i18next", "vue-i18n", "@formatjs/intl"))
    return pkgs, flags, alldeps


def recommend(pkgs, flags, alldeps):
    tools = {t["id"]: t for t in REG["tools"]}
    fronts = [p for p in pkgs if p["framework"] not in ("node",)] or pkgs
    react = max([p["react"] or 0 for p in fronts] or [0])
    tw = max([p["tailwind"] or 0 for p in fronts] or [0])
    fws = sorted({p["framework"] for p in fronts}) or ["static"]
    base_conflict = [x for x in tools["shadcn"]["conflicts"] if x in alldeps]
    use, cond, no, notes = [], [], [], []

    use.append(("impeccable", "مراجعة ونقد التصميم (/impeccable critique ثم audit) لكل مشروع"))
    pw = alldeps.get("@playwright/test") or alldeps.get("playwright")
    use.append(("playwright", f"استخدم نسخة المشروع {pw} ولا تضف إصدارًا ثانيًا" if pw else "المثبت مسبقًا في الحاوية عبر scripts/visual.cjs؛ لا تضفه للمشروع إلا لاختبارات دائمة في CI"))

    if react >= 18:
        if base_conflict:
            no.append(("shadcn", f"المشروع يستخدم مكتبة مكونات أساسية: {', '.join(base_conflict)} — لا مكتبة ثانية لوظيفة واحدة"))
        elif tw:
            why = "components.json موجود: أكمل عليه" if flags["components_json"] else (
                "مكونات بنمط shadcn موجودة (components/ui) بلا components.json: شغّل `shadcn info` أولًا ولا تستبدل الموجود" if flags["shadcn_like"] else
                f"React {react} + Tailwind v{tw}: `npx shadcn@4.23.1 init --rtl`")
            use.append(("shadcn", why))
        else:
            no.append(("shadcn", "لا Tailwind في المشروع؛ إدخال Tailwind قرار كبير يحتاج موافقة المالك. ابنِ على CSS الموجود"))
        if tw and not base_conflict:
            use.append(("magicui", "حركات مكونات (عبر shadcn registry) عند حاجة حقيقية"))
            use.append(("motion-primitives", "بديل لـ Magic UI لكل مكوّن — اختر واحدًا للوظيفة نفسها"))
            cond.append(("reactbits", "مؤثر خاص واحد لصفحة هبوط/Hero فقط؛ الترخيص Commons Clause"))
            cond.append(("aceternity", "مؤثر خاص فقط بعد مراجعة الترخيص؛ Pro ممنوع"))
        else:
            for t in ("magicui", "motion-primitives", "aceternity"):
                no.append((t, "تتطلب Tailwind" + (" ومكتبة الأساس متعارضة" if base_conflict else "")))
            cond.append(("reactbits", "مؤثر خاص واحد فقط بنكهة CSS (مثل @react-bits/<Name>-TS-CSS) لأن المشروع بلا Tailwind؛ الترخيص Commons Clause"))
        use.append(("motion", "motion/react محرك الحركة الوحيد عند حاجة لا تكفيها CSS (احترم prefers-reduced-motion)"))
    else:
        reason = (f"React {react} أقدم من 18" if react else f"الإطار {', '.join(fws)} ليس React")
        for t in ("shadcn", "magicui", "motion-primitives", "reactbits", "aceternity"):
            no.append((t, reason))
        if any(f in ("vue", "nuxt") for f in fws):
            use.append(("motion", "motion-v لـ Vue عند الحاجة، وإلا CSS"))
            notes.append("لـ Vue يوجد shadcn-vue (منفذ مجتمعي غير مسجل هنا): قيّمه في جلسة المشروع قبل أي إضافة")
        elif any(f == "svelte" for f in fws):
            notes.append("لـ Svelte: انتقالات Svelte المدمجة أولًا؛ shadcn-svelte منفذ مجتمعي يُقيَّم عند الحاجة")
        else:
            use.append(("motion", "CSS أولًا؛ وmotion (JS خالص) فقط عند حاجة حقيقية" +
                        ("، ويُخدم من ملفات المشروع نفسه لأن CSP هي script-src 'self' (لا CDN)" if flags["csp_self"] else "")))
        use.append(("ui-moments", "أنماط HTML/CSS مستقلة تناسب مشروعًا بلا إطار React (انسخ نمطًا واحدًا بترخيصه)"))

    if flags["csp_self"]:
        notes.append("CSP script-src 'self': لا سكربتات inline ولا CDN؛ كل مكتبة تُخدم محليًا")
    if not (flags["rtl"] or flags["i18n"]):
        notes.append("لم يُكتشف دعم RTL/i18n: تحقق من dir/lang قبل التصميم")
    dups = []
    for fn, names in REG["one_per_function"].items():
        found = sorted({ALIASES.get(n, n) for n in names if n in alldeps})
        raw = [n for n in names if n in alldeps]
        if len(found) > 1: dups.append((fn, raw))
        elif fn == "animation-engine" and {"motion", "framer-motion"} <= set(alldeps):
            dups.append((fn, ["motion", "framer-motion"]))
    return {"frameworks": fws, "react": react or None, "tailwind": tw or None, "use": use,
            "conditional": cond, "not_compatible": no, "duplicates": dups, "notes": notes,
            "always_skills": ["ui-ux-pro-max", "frontend-design", "impeccable", "dheeban-toolbox (axe وLighthouse)"]}


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    root = args[0] if args else "."
    if not os.path.isdir(root):
        print(f"المجلد غير موجود: {root}", file=sys.stderr); sys.exit(2)
    pkgs, flags, alldeps = scan(root)
    r = recommend(pkgs, flags, alldeps)
    r["packages"] = [{k: p[k] for k in ("dir", "framework", "react", "tailwind", "server")} for p in pkgs]
    r["flags"] = flags
    if "--json" in sys.argv:
        print(json.dumps(r, ensure_ascii=False, indent=1)); return
    print(f"# اكتشاف الواجهة: {os.path.basename(os.path.abspath(root))}")
    for p in r["packages"]:
        print(f"- {p['dir']}: {p['framework']}" + (f"، React {p['react']}" if p['react'] else "") +
              (f"، Tailwind v{p['tailwind']}" if p['tailwind'] else "") + (f"، خادم {'/'.join(p['server'])}" if p['server'] else ""))
    if not pkgs: print("- لا package.json" + ("؛ Python" if flags["python"] else "") + ("؛ PHP" if flags["php"] else "") + f"؛ صفحات HTML/قوالب: {flags['html_pages']}")
    sec = [("## معتمد لهذا المشروع", r["use"]), ("## مشروط (حاجة حقيقية فقط)", r["conditional"]), ("## غير متوافق", r["not_compatible"])]
    for title, items in sec:
        if items:
            print(title)
            for t, why in items: print(f"- {t}: {why}")
    if r["duplicates"]:
        print("## تكرار يجب حله قبل أي إضافة")
        for fn, names in r["duplicates"]: print(f"- {fn}: {' + '.join(names)}")
    if r["notes"]:
        print("## ملاحظات")
        for n in r["notes"]: print(f"- {n}")
    print("## مهارات تُستدعى دائمًا: " + "، ".join(r["always_skills"]))


if __name__ == "__main__":
    main()
