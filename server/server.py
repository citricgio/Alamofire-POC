#!/usr/bin/env python3
import json, ssl, sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

CERTS = Path(__file__).parent / "certs"
PORT = 8443
STRICT = "--strict" in sys.argv

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        peer = self.connection.getpeercert()
        if not peer:
            print(f"{self.path}: without client certificate -> 403 (empty data)")
            self.send_response(403)
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        cn = dict(x[0] for x in peer["subject"]).get("commonName")
        print(f"{self.path}: with client certificate CN={cn} -> 200")
        body = json.dumps({"ok": True, "clientCN": cn, "path": self.path}).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass

ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(CERTS / "server.pem", CERTS / "server.key")
ctx.load_verify_locations(CERTS / "ca.pem")
ctx.verify_mode = ssl.CERT_REQUIRED if STRICT else ssl.CERT_OPTIONAL

httpd = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
httpd.socket = ctx.wrap_socket(httpd.socket, server_side=True)
print(f"mTLS server on https://localhost:{PORT} (strict={STRICT})")
httpd.serve_forever()
