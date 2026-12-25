# The screen of the search engine. It only reads: a question comes in, and a table goes out.
import json, os, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import ask
HERE = os.path.dirname(os.path.realpath(__file__))
class Page(BaseHTTPRequestHandler):
    def answer(self, code, body, kind="application/json"):
        body = body if isinstance(body, bytes) else json.dumps(body).encode()
        self.send_response(code); self.send_header("Content-Type", kind + "; charset=utf-8"); self.send_header("Content-Length", str(len(body))); self.end_headers(); self.wfile.write(body)
    def do_GET(self):
        if self.path == "/": return self.answer(200, open(f"{HERE}/page.html", "rb").read(), "text/html")
        if self.path == "/tables": return self.answer(200, {lang: {t.capitalize() if lang == "kql" else t: ask.load(t, lang)[0] for t in ask.tables()} for lang in ("spl", "kql")})
        self.answer(404, {"error": "There is nothing here."})
    def do_POST(self):
        try:
            asked = json.loads(self.rfile.read(min(int(self.headers.get("Content-Length") or 0), 20_000)))
            columns, rows = ask.LANGUAGES[asked["lang"]](str(asked["text"]))
            self.answer(200, {"columns": columns, "rows": [[r.get(c) for c in columns] for r in rows[:200]], "total": len(rows)})
        except ask.Oops as e: self.answer(200, {"error": str(e)})
        except (KeyError, ValueError, TypeError): self.answer(400, {"error": "I do not understand that question."})
    def log_message(self, *a): pass
ThreadingHTTPServer(("", int(sys.argv[1])), Page).serve_forever()
