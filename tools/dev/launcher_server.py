"""launcher_server.py DIR: a small file server for tools/dev/launcher_setup.sh, on a free port of this PC (DIR/port). Serves DIR/www,
logs each request with its Range (DIR/requests), and does what DIR/mode says: ok, nomaps (404 for the maps), cut (half, then the
connection ends), cutonce, bad (the right size, wrong bytes), stall (half, then nothing), norange (always all of it)."""
import http.server, os, sys, time
D = sys.argv[1]


class Handler(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'

    def log_message(self, *a):
        pass

    def do_GET(self):
        name = os.path.basename(self.path)
        mode = open(D + '/mode').read().strip()
        rng = self.headers.get('Range')
        with open(D + '/requests', 'a') as f:
            f.write('%s %s\n' % (name, rng or 'all'))
        if not os.path.exists(D + '/www/' + name) or (mode == 'nomaps' and 'maps' in name):
            self.send_error(404)
            return
        data = open(D + '/www/' + name, 'rb').read()
        size, at = len(data), 0
        if rng and mode != 'norange':
            at = int(rng[6:].split('-')[0])
        body = data[at:] if mode != 'bad' else b'x' * (size - at)
        self.send_response(206 if at else 200)
        self.send_header('Content-Length', str(len(body)))
        if at:
            self.send_header('Content-Range', 'bytes %d-%d/%d' % (at, size - 1, size))
        self.end_headers()
        if mode in ('cut', 'cutonce', 'stall'):
            if mode == 'cutonce':
                open(D + '/mode', 'w').write('ok')
            self.wfile.write(body[:len(body) // 2])
            self.wfile.flush()
            if mode == 'stall':
                time.sleep(600)
            self.close_connection = True
            return
        self.wfile.write(body)


class Server(http.server.ThreadingHTTPServer):
    daemon_threads = True

    def server_bind(self):                  # (without the name look-up, slow on a PC without a network)
        import socketserver
        socketserver.TCPServer.server_bind(self)
        self.server_name, self.server_port = self.server_address[:2]


s = Server(('127.0.0.1', 0), Handler)
open(D + '/port.new', 'w').write(str(s.server_port))
os.rename(D + '/port.new', D + '/port')
s.serve_forever()
