#!/usr/bin/env python3
"""Copy the shared blocks from site/index.html into every other page in site/.

index.html is the source of truth for three blocks, marked like
    <!-- shared:header --> ... <!-- /shared:header -->
  base    the shared <style> in <head> (colors, type, buttons)
  header  the header, desktop nav, mobile menu and backdrop
  footer  the footer

For each other page that has the same markers, this replaces the block with the
home page's version, rewrites in-page links (#donate) to home links (/#donate),
marks the page's own nav link as current, and drops home-only bits.

Run after changing the header, menu or footer in index.html:
    python scripts/sync_pages.py
"""
import pathlib, re, sys

SITE = pathlib.Path(__file__).resolve().parent.parent / "site"
SKIP = {"index.html", "offline.html"}
BLOCKS = ("base", "header", "footer")

def block(text, name):
    m = re.search(rf"<!-- shared:{name} -->\n(.*?)\n<!-- /shared:{name} -->", text, re.S)
    return m

def for_subpage(html, page):
    html = re.sub(r'href="#top"', 'href="/"', html)
    html = re.sub(r'href="#([\w-]+)"', r'href="/#\1"', html)
    html = re.sub(r'<p class="install".*?</p>\n', '', html, flags=re.S)   # PWA install button lives on home only
    own = f'href="/{page}"'
    html = html.replace(f'<a {own}>', f'<a {own} aria-current="page">')
    html = html.replace(f'<a class="ml" {own}>', f'<a class="ml" {own} aria-current="true">')
    return html

def main():
    index = (SITE / "index.html").read_text(encoding="utf-8")
    src = {n: block(index, n) for n in BLOCKS}
    missing = [n for n, m in src.items() if not m]
    if missing:
        sys.exit(f"index.html is missing markers for: {', '.join(missing)}")
    changed = 0
    for page in sorted(SITE.glob("*.html")):
        if page.name in SKIP:
            continue
        text = page.read_text(encoding="utf-8")
        new = text
        for n in BLOCKS:
            m = block(new, n)
            if not m:
                print(f"  {page.name}: no {n} markers, skipped that block")
                continue
            body = src[n].group(1) if n == "base" else for_subpage(src[n].group(1), page.name)
            new = new[:m.start(1)] + body + new[m.end(1):]
        if new != text:
            page.write_text(new, encoding="utf-8")
            changed += 1
            print(f"  updated {page.name}")
    print(f"done: {changed} page(s) updated")

if __name__ == "__main__":
    main()
