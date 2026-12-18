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
# Fit the progress copy within the mobile viewport. The engine still owns
# progress, startup, and error state changes; the shell never claims a percentage
# when the browser did not report a total download size.
def replace_shell_once(source, old, new):
    assert source.count(old) == 1, f"Godot Web loader template changed: {old!r}"
    return source.replace(old, new, 1)

s = replace_shell_once(s, "\n#status-notice {", """
#sd-loading-caption {
	display: none;
	position: absolute;
	inset-inline: 5%;
	bottom: max(14%, 3.2rem);
	z-index: 1;
	text-align: center;
	padding: .6rem .7rem;
	border-radius: .5rem;
	background: #10283beb;
	color: #eef5f6;
	font: 600 clamp(.85rem, 3vw, 1.1rem)/1.35 system-ui, sans-serif;
}
#sd-loading-caption small {
	display: block;
	margin-top: .25rem;
	font-weight: 400;
}
#status-notice {""")
s = replace_shell_once(s, '<progress id="status-progress"></progress>', """<progress id="status-progress" aria-label="게임 다운로드 진행률"></progress>
			<div id="sd-loading-caption">
				<span id="sd-loading-amount">게임을 불러오는 중…</span>
				<small>팁: 참모회의에서 비용과 예상 결과를 비교한 뒤 집행할 수 있습니다.</small>
			</div>""")
s = replace_shell_once(s, "const statusNotice = document.getElementById('status-notice');",
    """const statusNotice = document.getElementById('status-notice');
	const loadingCaption = document.getElementById('sd-loading-caption');
	const loadingAmount = document.getElementById('sd-loading-amount');""")
s = replace_shell_once(s, "statusNotice.style.display = mode === 'notice' ? 'block' : 'none';",
    """statusNotice.style.display = mode === 'notice' ? 'block' : 'none';
		loadingCaption.style.display = mode === 'progress' ? 'block' : 'none';""")
s = replace_shell_once(s, "statusProgress.max = total;",
    """statusProgress.max = total;
					const percent = Math.floor(Math.max(0, Math.min(100, current * 100 / total)));
					loadingAmount.textContent = percent < 100
						? '게임 다운로드 ' + percent + '%'
						: '다운로드 100% · 게임 시작 준비 중…';""")
s = replace_shell_once(s, "statusProgress.removeAttribute('max');",
    """statusProgress.removeAttribute('max');
					loadingAmount.textContent = '게임을 불러오는 중…';""")

html.write_text(s, encoding="utf-8")
print("SEA_DOMINION_PWA_OK")
