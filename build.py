"""Sestaví jednosouborovou verzi pro studenty: fotku vloží přímo do HTML."""
import base64, pathlib

root = pathlib.Path(__file__).parent
html = (root / "kalkulacka.html").read_text(encoding="utf-8")
img = base64.b64encode((root / "fx-82cex.webp").read_bytes()).decode()
src = 'href="fx-82cex.webp"'
assert src in html, "odkaz na fotku nenalezen"
out = root / "fx-82CEX-emulator.html"
out.write_text(html.replace(src, f'href="data:image/webp;base64,{img}"'), encoding="utf-8")
(root / "docs").mkdir(exist_ok=True)
(root / "docs" / "index.html").write_text(out.read_text(encoding="utf-8"), encoding="utf-8")  # GitHub Pages
import shutil
for f in (root / "pwa").iterdir():  # ikony, manifest a offline režim pro instalaci na telefon
    if f.suffix != ".ps1":
        shutil.copy(f, root / "docs" / f.name)
print("hotovo:", out.name, out.stat().st_size // 1024, "kB")
