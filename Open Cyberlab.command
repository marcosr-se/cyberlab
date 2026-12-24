#!/bin/zsh
# Double click: opens Docker if needed, starts the lab and shows it in the browser.
cd "$(dirname "$0")"
export PATH="/opt/homebrew/bin:/usr/local/bin:$HOME/.docker/bin:$PATH"
fail() { echo "\n$1"; read -k1 "?Press any key to close."; exit 1; }
command -v node >/dev/null || fail "Node is not installed."
command -v docker >/dev/null || fail "Docker is not installed."
if ! docker info >/dev/null 2>&1; then
  echo "Opening Docker, this can take a minute…"
  open -g -a Docker
  for i in {1..90}; do docker info >/dev/null 2>&1 && break; sleep 2; done
  docker info >/dev/null 2>&1 || fail "Docker did not start. Open it, see if it asks for something, and try again."
fi
[ -d node_modules ] || npm ci --ignore-scripts || fail "The libraries could not be installed. Is there internet?"
if curl -s -m 3 http://localhost:5180/api/state >/dev/null; then open http://localhost:5180; exit 0; fi
(sleep 2; open http://localhost:5180) &
echo "Cyberlab is running. Keep this window open, and press Control+C to stop it."
node server.js
