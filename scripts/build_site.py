#!/usr/bin/env python3
"""Renders the public pages in site/pages.py into build/web.

The Flutter app draws to a canvas, which search engines and AI assistants
cannot read, so everything meant to be found is plain HTML. Run it after
`flutter build web` (scripts/build.sh does both).
"""
import hashlib
import json
import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
OUT = ROOT / "build" / "web"
sys.path.insert(0, str(ROOT / "site"))
import pages  # noqa: E402

BASE = "https://charityprogress.com"
NAV = [("/guides/fundraising-thermometer", "Guide"), ("/faq", "FAQ"),
       ("/about-us", "About"), ("/contact-us", "Contact")]


def jsonld(data):
    text = json.dumps(data, ensure_ascii=False).replace("<", "\\u003c")
    return f'<script type="application/ld+json">{text}</script>'


def layout(page):
    path = page["path"]
    url = BASE + path
    crumbs = "" if path == "/" or page.get("noindex") else jsonld({
        "@context": "https://schema.org", "@type": "BreadcrumbList",
        "itemListElement": [
            {"@type": "ListItem", "position": 1, "name": "Home",
             "item": BASE + "/"},
            {"@type": "ListItem", "position": 2, "name": page["h1"],
             "item": url}]})
    schema = "".join(jsonld(s) for s in page.get("schema", []))
    nav = "".join(
        f'<a href="{href}"{" aria-current=page" if href == path else ""}>{label}</a>'
        for href, label in NAV)
    robots = '<meta name="robots" content="noindex">' if page.get("noindex") \
        else f'<link rel="canonical" href="{url}">'
    script = '<script src="/site.js" defer></script>' if path == "/" else ""
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{page["title"]}</title>
<meta name="description" content="{page["description"]}">
{robots}
<meta property="og:type" content="website">
<meta property="og:site_name" content="Charity Progress">
<meta property="og:title" content="{page["title"]}">
<meta property="og:description" content="{page["description"]}">
<meta property="og:url" content="{url}">
<meta property="og:image" content="{BASE}/og.png">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:image:alt" content="A fundraising thermometer beside the words: Show your fundraiser’s progress, live">
<meta name="twitter:card" content="summary_large_image">
<meta name="theme-color" content="#4f46e5">
<link rel="icon" href="/favicon.svg" type="image/svg+xml">
<link rel="icon" href="/favicon.png" type="image/png">
<link rel="apple-touch-icon" href="/icons/Icon-192.png">
<link rel="stylesheet" href="/site.css">
{schema}{crumbs}{script}
</head>
<body>
<a class="skip" href="#main">Skip to content</a>
<header class="top"><div class="wrap">
<a class="brand" href="/"><img src="/favicon.svg" alt="" width="28" height="28">Charity Progress</a>
<nav aria-label="Main">{nav}<a href="/sign-in">Sign in</a><a class="button small" href="/sign-up">Start free</a></nav>
</div></header>
<main id="main">{page["body"]}</main>
<footer><div class="wrap">
<p>Charity Progress is a free, open-source fundraising goal tracker.</p>
<nav aria-label="Footer">{nav}<a href="/privacy">Privacy</a><a href="/terms">Terms</a><a href="{pages.GITHUB}">Source code</a></nav>
</div></footer>
</body>
</html>
"""


def version_app_shell():
    """Moves the Flutter page to app.html and gives its scripts versioned URLs,
    because browsers may hold older copies for up to a year."""
    main_js = (OUT / "main.dart.js").read_bytes()
    version = hashlib.sha256(main_js).hexdigest()[:12]
    bootstrap = OUT / "flutter_bootstrap.js"
    text = bootstrap.read_text()
    versioned = f'"mainJsPath":"main.dart.js?v={version}"'
    if versioned not in text:
        changed = text.replace('"mainJsPath":"main.dart.js"', versioned)
        if changed == text:
            sys.exit("flutter_bootstrap.js has an unexpected format")
        bootstrap.write_text(changed)
    shell_path = OUT / "app.html"
    index = (OUT / "index.html").read_text()
    if 'src="flutter_bootstrap.js"' in index:
        shell_path.write_text(index.replace(
            'src="flutter_bootstrap.js"',
            f'src="flutter_bootstrap.js?v={version}"'))
    elif not shell_path.exists():
        sys.exit("build/web/index.html is not the Flutter page; rebuild first")


def main():
    version_app_shell()
    for page in pages.PAGES:
        name = "index" if page["path"] == "/" else page["path"].strip("/")
        target = OUT / f"{name}.html"
        target.parent.mkdir(parents=True, exist_ok=True)
        target.write_text(layout(page))
    public = [p for p in pages.PAGES if not p.get("noindex")]
    urls = "".join(f"<url><loc>{BASE}{p['path']}</loc>"
                   f"<lastmod>{pages.UPDATED}</lastmod></url>" for p in public)
    (OUT / "sitemap.xml").write_text(
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
        f"{urls}</urlset>\n")
    links = "\n".join(f"- [{p['h1']}]({BASE}{p['path']}): {p['description']}"
                      for p in public)
    (OUT / "llms.txt").write_text(f"{pages.LLMS}\n## Pages\n\n{links}\n")
    for name in ("site.css", "site.js"):
        shutil.copy(ROOT / "site" / name, OUT / name)
    shutil.copy(ROOT / "site" / "service_worker_cleanup.js",
                OUT / "flutter_service_worker.js")
    for page in OUT.rglob("*.html"):
        for link in re.findall(r'href="(/[^"#?]*)"', page.read_text()):
            known = (OUT / link.strip("/")).is_file() \
                or (OUT / f"{link.strip('/') or 'index'}.html").is_file() \
                or link in ("/sign-in", "/sign-up")
            if not known:
                sys.exit(f"{page.name} links to missing page {link}")
    print(f"Rendered {len(pages.PAGES)} pages")


if __name__ == "__main__":
    main()
