#!/usr/bin/env python3
"""The services of this server.  lantern.py website | stock | old NAME PORT"""
import http.server, socket, socketserver, sys

CONF, KEY, DATA = "/etc/lantern/stock.conf", "/etc/lantern/stock.key", "/var/lib/lantern/stock.csv"


def lamps():
    """Asks the stock, on this same machine, with the key."""
    try:
        key = open(KEY).read().strip()
        with socket.create_connection(("127.0.0.1", 5432), timeout=3) as s:
            f = s.makefile("rw")
            f.write(key + "\n")
            f.flush()
            answer = f.readline().split()
        return answer[1] if answer[:1] == ["lamps"] else None
    except (OSError, IndexError):
        return None


class Page(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        n = lamps()
        text = f"<p>Lamps left: <b>{n}</b></p>" if n else "<p>We cannot see how many lamps are left. The stock does not answer us.</p>"
        body = ("<!DOCTYPE html><html lang=en><title>Lantern</title><style>body{font:18px system-ui;margin:3rem auto;max-width:30rem}</style>"
                f"<h1>Lantern Supplies</h1><p>Lamps for boats, since 1987.</p>{text}</html>\n").encode()
        self.send_response(200 if n else 503)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


class Stock(socketserver.StreamRequestHandler):
    timeout = 20

    def handle(self):
        try:
            asked = self.rfile.readline(200).decode(errors="replace").strip()
            good = asked and asked == open(KEY).read().strip()
            self.wfile.write((open(DATA).read().strip().replace(";", " ") if good else "Wrong key.").encode() + b"\n")
        except OSError:
            pass


class Old(socketserver.BaseRequestHandler):
    def handle(self):
        self.request.sendall(f"LANTERN {sys.argv[2].upper()} OF THE 2019 FAIR. Thank you for coming!\n".encode())


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = daemon_threads = True


if __name__ == "__main__":
    if sys.argv[1] == "website":
        Server(("", 80), Page).serve_forever()
    elif sys.argv[1] == "stock":
        conf = dict(line.strip().replace(" ", "").split("=", 1) for line in open(CONF) if "=" in line and not line.startswith("#"))
        Server((conf["listen"], int(conf.get("port", 5432))), Stock).serve_forever()
    else:
        Server(("", int(sys.argv[3])), Old).serve_forever()
