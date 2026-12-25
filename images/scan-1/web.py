#!/usr/bin/env python3
"""The shop window of Lantern."""
import http.server, time

VERSION = "@VERSION@"
settings = dict(line.strip().split("=", 1) for line in open("/etc/lantern/web.conf") if "=" in line)


class Window(http.server.BaseHTTPRequestHandler):
    timeout = 1  # whoever knocks without asking anything does not keep the door busy

    def version_string(self):
        return f"lantern-web/{VERSION}"

    def do_GET(self):
        page, code = "There is no such page.\n", 404
        if self.path == "/":
            page, code = f"Lantern. Good light since 1987. There are {settings['lamps']} lamps in the shop.\n", 200
        if self.path == "/status":  # only 1.4.2
            page, code = "".join(f"{k}={v}\n" for k, v in settings.items()), 200  # only 1.4.2
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(page)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(page.encode())

    do_HEAD = do_GET

    def log_request(self, code="-", size="-"):
        line = "".join(c if c.isprintable() and c != '"' else "?" for c in getattr(self, "requestline", ""))[:200]
        agent = self.headers.get("User-Agent", "-") if getattr(self, "headers", None) else "-"
        with open("/var/log/lantern/website.log", "a") as f:
            f.write(f'{self.client_address[0]} - - [{time.strftime("%d/%b/%Y:%H:%M:%S +0000", time.gmtime())}] "{line}" {int(code)} {size} "-" "{agent[:150]}"\n')

    def log_message(self, *_):
        pass


http.server.ThreadingHTTPServer(("", 80), Window).serve_forever()
