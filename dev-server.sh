#!/usr/bin/env bash
# Serves the website from the repo root for local development,
# mirroring what GitHub Pages would show before you push.
set -euo pipefail

# Constants: overridable via environment.
PORT="${PORT:-8080}"
BIND="${BIND:-127.0.0.1}"

port_in_use() {
    # Returns 0 if the port is in use, 1 if it is free to bind.
    python3 -c '
import socket, sys
s = socket.socket()
# Match http.server bind semantics (allow_reuse_address) so TIME_WAIT
# sockets from a recently killed server do not cause false positives.
s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
try:
    s.bind((sys.argv[1], int(sys.argv[2])))
    sys.exit(1)  # bind succeeded: port is free
except OSError:
    sys.exit(0)  # bind failed: port is in use
finally:
    s.close()
' "${BIND}" "${PORT}"
}

start_server() {
    local root
    root="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

    if port_in_use; then
        echo "Error: port ${PORT} is already in use on ${BIND}." >&2
        echo "Kill the process holding it, or pick another port, e.g.:" >&2
        echo "  PORT=3000 ./dev-server.sh" >&2
        exit 1
    fi

    echo "Serving ${root}"
    echo "Open:   http://${BIND}:${PORT}"
    echo "Stop:   Ctrl+C"
    echo

    # exec replaces this shell with the server so signals (Ctrl+C) forward cleanly.
    exec python3 -m http.server "${PORT}" --bind "${BIND}" --directory "${root}"
}

main() {
    start_server
}

main "$@"
