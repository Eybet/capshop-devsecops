from http.server import BaseHTTPRequestHandler, HTTPServer

import requests  # noqa: F401  (dépendance volontairement ancienne)


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"service legacy\n")


HTTPServer(("0.0.0.0", 8080), Handler).serve_forever()
