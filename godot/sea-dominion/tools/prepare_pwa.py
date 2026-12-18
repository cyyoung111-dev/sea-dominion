import json, pathlib, sys
out = pathlib.Path(sys.argv[1])
html = out / "index.html"
manifest = out / "index.manifest.json"
assert manifest.is_file(), "Godot PWA manifest missing"
data = json.loads(manifest.read_text())
data.update(name="해양패권 (Sea Dominion)", short_name="해양패권", id="./", start_url="./", scope="./", display="standalone", orientation="any", lang="ko", theme_color="#10283b", background_color="#10283b")
assert data.get("icons"), "PWA icons missing"
for icon in data["icons"]:
    assert (out / icon["src"]).is_file(), icon
manifest.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
s = html.read_text()
assert "index.manifest.json" in s and "index.service.worker.js" in s, "PWA registration missing"
assert (out / "index.service.worker.js").is_file()
s = s.replace('<html lang="en">', '<html lang="ko">').replace('<title>Sea Dominion — Godot Prototype</title>', '<title>해양패권 (Sea Dominion)</title>')
s = s.replace("</head>", '<meta name="theme-color" content="#10283b"><meta name="apple-mobile-web-app-capable" content="yes"><meta name="apple-mobile-web-app-title" content="해양패권"></head>', 1)
html.write_text(s, encoding="utf-8")
print("SEA_DOMINION_PWA_OK")
