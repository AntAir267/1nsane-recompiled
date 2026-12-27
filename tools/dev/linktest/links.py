"""links.py LAUNCHER STANDIN: a player's own files stay as they are when the user folder's game/, mods/ or build/unpack (or something in
them) is a link to them. Windows: junctions and hard links (no administrator needed; links to single files too, where Windows allows them).
Elsewhere: symbolic and hard links. A stand-in download (standin.c), no part of the game, no internet. Prints ok, FAIL or skip per
check; exits 1 on a FAIL. Works in a new folder beside where it is started (links-<number>), which it leaves."""
import hashlib, http.server, io, os, shutil, subprocess, sys, tarfile, threading
WIN = os.name == 'nt'; EXE = '.exe' if WIN else ''
launcher, standin = (os.path.abspath(p) for p in sys.argv[1:3])
W = os.path.abspath(f'links-{os.getpid()}'); os.makedirs(W); fails = 0
J = os.path.join

def write(p, text):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'wb') as f: f.write(text.encode())
def read(p):
    try:
        with open(p, 'rb') as f: return f.read()
    except OSError: return None
def sha(b): return hashlib.sha256(b).hexdigest()
def check(what, ok):
    global fails
    fails += not ok
    print(('ok   ' if ok else 'FAIL ') + what, flush=True)
def dlink(target, link):
    if WIN:
        import _winapi
        _winapi.CreateJunction(target, link)
    else: os.symlink(target, link)
def is_link(p):
    try: st = os.lstat(p)
    except OSError: return False
    return st.st_reparse_tag in (0xA0000003, 0xA000000C) if WIN else os.path.islink(p)
def tree(d):
    out = {}
    for r, ds, fs in os.walk(d):
        for f in fs:
            if f != '.gog-checked': out[os.path.relpath(J(r, f), d)] = read(J(r, f))
    return out

# ---- the stand-in download and "the player's GOG copy"
B, COPY = J(W, 'bundle'), J(W, 'copy')
GOG = {'Game.exe': 'not the game\n', 'data/a.dat': 'gog data\n'}
def copy_to(d):
    for n, t in GOG.items(): write(J(d, n), t)
copy_to(COPY); write(J(W, 'setup.exe'), 'installer')
write(J(B, 'VERSION'), '1nsane-recompiled 9.9.9-test\n'); write(J(B, 'builds', 'gog_1_0.py'), '')
write(J(B, 'builds', 'gog_1_0.manifest.sha256'), ''.join(f'{sha(t.encode())}  {n}\n' for n, t in GOG.items()))
for n in ('include', 'lib', 'bin', 'tools', 'python', 'zig'): os.makedirs(J(B, n), exist_ok=True)
for n in ('zig/zig', 'innoextract', 'python/python' if WIN else 'translate'): shutil.copy(standin, J(B, n + EXE))
packs = {}
for n, d, f in (('fan-cars.tar', 'Cars', 'car.zip'), ('fan-maps.tar', 'Maps', 'map.zip')):
    m = io.BytesIO(); data = f'pack {f}'.encode()
    with tarfile.open(fileobj=m, mode='w') as t:
        i = tarfile.TarInfo(d); i.type = tarfile.DIRTYPE; i.mode = 0o755; t.addfile(i)
        i = tarfile.TarInfo(f'{d}/{f}'); i.size = len(data); i.mode = 0o644; t.addfile(i, io.BytesIO(data))
    packs['/' + n] = m.getvalue()
class Serve(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        b = packs.get(self.path)
        self.send_response(200 if b else 404); self.send_header('Content-Length', str(len(b or b''))); self.end_headers(); self.wfile.write(b or b'')
    def log_message(self, *a): pass
srv = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Serve); threading.Thread(target=srv.serve_forever, daemon=True).start()
write(J(B, 'fanpack.txt'), f'url http://127.0.0.1:{srv.server_port}\n' + ''.join(f'{sha(b)} {len(b)} {n[1:]}\n' for n, b in packs.items()))

env = dict(os.environ, INSANE_BUNDLE=B, LINKTEST_COPY=COPY, SDL_VIDEO_DRIVER='dummy', SDL_RENDER_DRIVER='software')
env.pop('XDG_DATA_HOME', None)
def setup(src, *more):
    with open(J(W, 'last.log'), 'ab') as log:
        try: return subprocess.run([launcher, '--setup-from', src, '--no-launch', *more], env=dict(env, INSANE_USER=U), stdout=log, stderr=log, timeout=60).returncode == 0
        except subprocess.TimeoutExpired: return False
def new(name):
    """U: a new user folder; P: a game folder of the player's own, patched"""
    global U, P
    U, P = J(W, 'u-' + name), J(W, 'player-' + name); os.makedirs(U)
    for n, t in {'Game.exe': 'patched', 'data/a.dat': 'own data', 'save.dat': 'save'}.items(): write(J(P, n), t)
def ours(): return all(read(J(U, 'game', n)) == t.encode() for n, t in GOG.items())
def run(what, src, *more, right=True, want=True):
    before = tree(P)
    check(f'{what}: ' + ('set up' if want else 'refused'), setup(src, *more) == want)
    check('  ... the player\'s own files unchanged', tree(P) == before)
    if right and want: check('  ... our copy is right', ours())

print('== game/')
new('folder'); dlink(P, J(U, 'game')); run('game/ linked to a patched game, a GOG folder chosen', COPY)
new('installer'); dlink(P, J(U, 'game')); run('... the installer chosen', J(W, 'setup.exe'))
new('right'); copy_to(P); dlink(P, J(U, 'game')); run('game/ linked to a right copy', COPY); check('  ... still the link', is_link(J(U, 'game')))
new('itself'); copy_to(P); dlink(P, J(U, 'game')); run('... that copy chosen by its own name', P)
new('inner'); os.mkdir(J(U, 'game')); dlink(J(P, 'data'), J(U, 'game', 'data')); run('only game/data linked', COPY)
new('hard'); os.makedirs(J(U, 'game', 'data')); [os.link(J(P, n), J(U, 'game', n)) for n in GOG]; run('each file hard-linked', COPY)
new('hardself'); copy_to(P); os.makedirs(J(U, 'game', 'data')); [os.link(J(P, n), J(U, 'game', n)) for n in GOG]; run('... and those files chosen', P)
new('files'); copy_to(P); os.makedirs(J(U, 'game', 'data'))
try:
    for n in GOG: os.symlink(J(P, n), J(U, 'game', n))
    run('each file a symbolic link, and those files chosen', P)
except OSError: print('skip each file a symbolic link (Windows allows it only to administrators or in developer mode)')
new('bad'); dlink(P, J(U, 'game')); write(J(W, 'wrong', 'Game.exe'), 'wrong'); run('a wrong copy chosen', J(W, 'wrong'), want=False); check('  ... the link too', is_link(J(U, 'game')))
new('sub'); copy_to(J(P, '1NSANE')); dlink(P, J(U, 'game')); run('game/ linked to the folder above the copy, chosen through it', J(U, 'game', '1NSANE'))

print('== build/unpack')
new('unpack'); os.mkdir(J(U, 'build')); dlink(P, J(U, 'build', 'unpack')); run('build/unpack a link', J(W, 'setup.exe'))
new('unpackin'); os.makedirs(J(U, 'build', 'unpack', 'x')); dlink(P, J(U, 'build', 'unpack', 'x', 'there'))
os.mkdir(J(W, 'gone')); dlink(J(W, 'gone'), J(U, 'build', 'unpack', 'gone')); os.rmdir(J(W, 'gone'))
run('links in build/unpack, one leading nowhere', J(W, 'setup.exe')); check('  ... the folder is gone', not os.path.lexists(J(U, 'build', 'unpack')))

print('== mods/')
def mine():
    for n, t in {'Cars/car.zip': 'my car', 'Maps/own.zip': 'my map', 'fan-cars.tar': 'my download'}.items(): write(J(P, n), t)
def pack_in(d): return all(read(J(U, d, *n)) == f'pack {n[1]}'.encode() for n in (('Cars', 'car.zip'), ('Maps', 'map.zip')))
new('mods'); mine(); dlink(P, J(U, 'mods')); run('mods/ linked to the player\'s cars, the fan pack added', COPY, '--fan-pack')
check('  ... the pack in a folder of its own', pack_in('fan-pack')); check('  ... and listed', f'cars {U}/fan-pack/Cars' in (read(J(U, 'mods.txt')) or b'').decode().splitlines())
new('modsin'); mine(); os.mkdir(J(U, 'mods')); dlink(J(P, 'Cars'), J(U, 'mods', 'Cars')); run('only mods/Cars linked', COPY, '--fan-pack')
new('listed'); mine(); dlink(P, J(U, 'mods')); listed = f'cars {U}/mods/Cars\nmaps {U}/mods/Maps\n'; write(J(U, 'mods.txt'), listed)
run('linked and already listed', COPY, '--fan-pack'); check('  ... no second copy', not os.path.exists(J(U, 'fan-pack')) and read(J(U, 'mods.txt')) == listed.encode())
new('both'); mine(); dlink(P, J(U, 'mods')); dlink(P, J(U, 'fan-pack')); run('mods/ and fan-pack/ both links', COPY, '--fan-pack', want=False)
new('plain'); run('no links', COPY, '--fan-pack'); check('  ... the pack in mods/', pack_in('mods'))
print(f'FAILED: {fails}' if fails else 'ALL OK'); sys.exit(fails > 0)
