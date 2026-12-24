#!/usr/bin/env python3
"""The beacon of the station: it tells the boats if the light is on."""
import socketserver

VERSION = "@VERSION@"
settings = {}
for line in open("/etc/lantern/beacon.conf"):
    if "=" in line and not line.startswith("#"):
        name, value = line.strip().split("=", 1)
        settings[name.strip()] = value.strip()


def answer(word):
    if word == "LIGHT":
        return f"The light is on. One turn every {settings['seconds']} seconds."
    if word == "DEBUG":  # only 2.1
        return "DEBUG " + " ".join(f"{name}={settings[name]}" for name in settings)  # only 2.1
    return "I only understand LIGHT."


class Talk(socketserver.StreamRequestHandler):
    timeout = 60

    def say(self, text):
        self.wfile.write((text + "\n").encode())

    def handle(self):
        try:
            self.say(f"LANTERN BEACON {VERSION}\nStation: {settings['station']}\nType LIGHT and press Enter.")
            self.say(answer(self.rfile.readline(200).decode(errors="replace").strip().upper()))
        except OSError:
            pass  # the visitor left


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = daemon_threads = True


Server(("", int(settings.get("port", 5000))), Talk).serve_forever()
