#!/usr/bin/env python3
"""The fog horn of the station."""
import socketserver

VERSION = "@VERSION@"
settings = {}
for line in open("/etc/lantern/horn.conf"):
    if "=" in line and not line.startswith("#"):
        name, value = line.strip().split("=", 1)
        settings[name.strip()] = value.strip()


def answer(word):
    if word == "STATUS":
        return "The horn is ready."
    if word == "TEST" and settings.get("test") == "on":
        return "HOOOONK! The whole harbour is awake now."
    if word == "TEST":
        return "The test is turned off."
    return "I only understand STATUS."


class Talk(socketserver.StreamRequestHandler):
    timeout = 60

    def say(self, text):
        self.wfile.write((text + "\n").encode())

    def handle(self):
        try:
            self.say(f"LANTERN HORN {VERSION}\nType STATUS and press Enter.")
            self.say(answer(self.rfile.readline(200).decode(errors="replace").strip().upper()))
        except OSError:
            pass  # the visitor left


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = daemon_threads = True


Server(("", int(settings.get("port", 7000))), Talk).serve_forever()
