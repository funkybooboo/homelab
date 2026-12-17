#!/usr/bin/env python3
"""wb.py -- the writebook CLI for the homelab knowledge base
(USER-17; ADR-0025). Speaks the writebook JSON API with the
agent's OAuth credential: exchanges it (exactly as the MCP
server's exchange.rs does) for a short-lived API token.

API shapes (from the writebook source):
  - books:     POST /books.json   {book: {title, author, subtitle}}
  - sections:  POST /books/:id/sections.json {leaf: {title: ...}}
               (a section's body IS its title page text)
  - pages:     POST /books/:id/pages.json {page: {body: markdown}}
               (the page title = the body's first # heading)
  - updates:   PATCH /books/:id/pages/:pid.json {page: {body}}
  - deletes:  DELETE /books/:id/{pages,sections}/:pid.json

Usage:
  wb.py list
  wb.py id <title>
  wb.py new <title> [author] [subtitle]
  wb.py pages <book_id>                  ordered pages+sections
  wb.py read <book_id> [page_id]         a page or the tree, as text
  wb.py section <book_id> <title>
  wb.py page <book_id> <file.md>         body = the file (first # is the title)
  wb.py update <book_id> <page_id> <file.md>
  wb.py rm <book_id> <pages|sections> <id>
  wb.py search [book_id] <query>
"""
import json, os, subprocess, sys, time

HOME = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
AUTH = os.path.expanduser("~/.pi/agent/mcp-auth.json")
SECRET_FILE = f"{HOME}/local/writebook.env"
BASE = "https://writebook.tail54538d.ts.net"
MCP_KEY = "mcp__writebook|https://writebook.tail54538d.ts.net:8443/mcp"

_cache = {}

def api_token():
    e = json.load(open(AUTH))[MCP_KEY]
    tok = e["tokens"]["access_token"]
    if time.time() > int(e.get("tokensExpireAt", 0)) / 1000 - 60:
        sys.exit("the pi OAuth token expired -- re-run: pi mcp login writebook")
    secret = ""
    for line in open(SECRET_FILE):
        if line.startswith("WRITEBOOK_MCP_SECRET="):
            secret = line.split("=", 1)[1].strip()
    if "api" in _cache and time.time() < _cache["exp"]:
        return _cache["api"]
    p = subprocess.run(["curl", "-sk", "-X", "POST", f"{BASE}/oauth/tokens",
        "--data-urlencode", "grant_type=urn:ietf:params:oauth:grant-type:token-exchange",
        "--data-urlencode", "client_id=writebook-mcp-server",
        "--data-urlencode", f"client_secret={secret}",
        "--data-urlencode", f"subject_token={tok}",
        "--data-urlencode", "subject_token_type=urn:ietf:params:oauth:token-type:access_token",
        "--max-time", "20"], capture_output=True, text=True)
    body = json.loads(p.stdout or "{}")
    if "access_token" not in body:
        sys.exit(f"exchange refused: {json.dumps(body)[:200]}")
    _cache["api"] = body["access_token"]
    _cache["exp"] = time.time() + int(body.get("expires_in", 300)) - 20
    return _cache["api"]

def call(method, path, body=None):
    p = subprocess.run([
        "curl", "-sk", "-X", method, f"{BASE}{path}",
        "-H", f"Authorization: Bearer {api_token()}",
        "-H", "Content-Type: application/json",
        "-H", "Accept: application/json",
        *(["--data", json.dumps(body)] if body else []),
        "--max-time", "30", "-w", "\n%{http_code}",
    ], capture_output=True, text=True)
    out, code = p.stdout.rsplit("\n", 1)
    try:
        data = json.loads(out)
    except Exception:
        data = out
    return int(code), data

def rm(page_id):
    return subprocess.run(["rm", "-f", page_id]).returncode

def main():
    a = sys.argv[1:]
    if not a:
        print(__doc__); return
    cmd, a = a[0], a[1:]
    if cmd == "list":
        code, books = call("GET", "/books.json")
        for b in books if isinstance(books, list) else []:
            print(f"{b['id']:4}  {b['title']}  ({b.get('author') or '-'})")
    elif cmd == "id" and a:
        code, books = call("GET", "/books.json")
        for b in books:
            if b["title"].lower() == a[0].lower():
                print(b["id"]); return
        sys.exit(f"no book titled {a[0]!r}")
    elif cmd == "new" and a:
        code, b = call("POST", "/books.json", {"book": {
            "title": a[0],
            "author": a[1] if len(a) > 1 else "Nate Stott",
            "subtitle": a[2] if len(a) > 2 else ""}})
        print(f"{code} book {b.get('id')}: {b.get('title')}")
    elif cmd == "pages" and a:
        code, tree = call("GET", f"/books/{a[0]}/manifest.json")
        def walk(nodes, depth=0):
            if isinstance(nodes, list):
                for n in nodes:
                    if isinstance(n, dict):
                        print(f"{n.get('id','?'):>5}  {'  '*depth}{n.get('type','?')}: {n.get('title') or n.get('name','')}")
                        walk(n.get("children") or n.get("leaves") or n.get("sections"), depth+1)
        if isinstance(tree, list):
            walk(tree)
        elif isinstance(tree, dict):
            for k in ("leaves", "sections", "children", "manifest"):
                if k in tree:
                    walk(tree[k]); break
            else:
                print(json.dumps(tree, indent=1)[:2000])
    elif cmd == "read" and a:
        code, data = call("GET", f"/books/{a[0]}.json" if len(a) == 1
                          else f"/books/{a[0]}/pages/{a[1]}.json")
        out = json.dumps(data, indent=1) if not isinstance(data, str) else data
        print(out[:5000])
    elif cmd == "section" and len(a) >= 2:
        code, r = call("POST", f"/books/{a[0]}/sections.json",
                       {"leaf": {"title": a[1]}})
        print(f"{code} section {r.get('id') if isinstance(r, dict) else r}: {a[1]}")
    elif cmd == "page" and len(a) >= 3:
        code, r = call("POST", f"/books/{a[0]}/pages.json",
                       {"page": {"body": open(a[2]).read()},
                        "leaf": {"title": a[1]}})
        if isinstance(r, dict):
            print(f"{code} page {r.get('id')}: {a[1]}")
        else:
            print(f"{code} {str(r)[:200]}")
    elif cmd == "update" and len(a) >= 4:
        code, r = call("PATCH", f"/books/{a[0]}/pages/{a[1]}.json",
                       {"page": {"body": open(a[3]).read()},
                        "leaf": {"title": a[2]}})
        print(f"{code}: {str(r)[:200]}")
    elif cmd == "rm" and len(a) >= 3:
        code, r = call("DELETE", f"/books/{a[0]}/{a[1]}/{a[2]}.json")
        print(f"{code}: {str(r)[:120]}")
    elif cmd == "search" and a:
        q = a[-1]
        bid = a[0] if len(a) > 1 else ""
        code, r = call("GET", f"/search.json?q={q}&book_id={bid}")
        print(json.dumps(r, indent=1)[:3000])
    else:
        print(__doc__)

if __name__ == "__main__":
    main()
