#!/usr/bin/env python3
from http.server import BaseHTTPRequestHandler, HTTPServer
from html import escape
import os

class AdminHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path not in ("/", "/index.html"):
            self.send_error(404)
            return

        # These headers are supplied by Authentik Forward Auth via Traefik.
        username = self.headers.get("X-authentik-username", "Niet beschikbaar")
        email = self.headers.get("X-authentik-email", "Niet beschikbaar")
        name = self.headers.get("X-authentik-name", "Niet beschikbaar")
        groups = self.headers.get("X-authentik-groups", "Niet beschikbaar")

        def safe(value):
            return escape(value, quote=True)

        page = f"""<!DOCTYPE html>
<html lang="nl">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>PixelPeak — Admin</title>
<style>
body {{ font-family: system-ui, sans-serif; background: #101820; color: #e8eef2;
       max-width: 850px; margin: 3rem auto; padding: 0 1.2rem; }}
header, section {{ background: #1c2a35; border: 1px solid #354957;
                   border-radius: 12px; padding: 1.5rem; margin-bottom: 1rem; }}
h1 {{ margin-top: 0; }} h2 {{ color: #9ed5c5; }}
table {{ width: 100%; border-collapse: collapse; }}
td {{ padding: .8rem .4rem; border-bottom: 1px solid #354957; overflow-wrap: anywhere; }}
td:first-child {{ color: #9ed5c5; width: 30%; font-weight: 600; }}
small {{ color: #aab8c2; }}
</style>
</head>
<body>
<header>
<h1>PixelPeak Admin Portal</h1>
<p>Beveiligde beheeromgeving voor PixelPeak Studios.</p>
<small>Authenticatie en toegangscontrole worden afgehandeld door Authentik.</small>
</header>
<section>
<h2>Aangemelde beheerder</h2>
<table>
<tr><td>Gebruikersnaam</td><td>{safe(username)}</td></tr>
<tr><td>Naam</td><td>{safe(name)}</td></tr>
<tr><td>E-mail</td><td>{safe(email)}</td></tr>
<tr><td>Groepen</td><td>{safe(groups)}</td></tr>
</table>
</section>
<section>
<h2>Beheerstatus</h2>
<p>Je hebt toegang tot deze pagina via de beveiligde PixelPeak-beheerroute.</p>
<p><small>Interne adminapp — geen rechtstreekse login of publieke backendtoegang.</small></p>
</section>
</body>
</html>"""

        body = page.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Content-Security-Policy", "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; frame-ancestors 'none'")
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, fmt, *args):
        print(f"[adminapp] {self.address_string()} - {fmt % args}")

server = HTTPServer(("0.0.0.0", 8080), AdminHandler)
print("PixelPeak Adminapp listening on port 8080", flush=True)
server.serve_forever()
