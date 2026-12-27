#!/usr/bin/env python3
"""clean_check.py APPIMAGE OUT [ANTTOOLS]: the finished Linux download on a clean Ubuntu (clean.toml), by AntTools'
release/clean_test.py. Needs podman and AntTools (default: the folder AntTools beside this project's). Prints its report; exit 1 on a failure."""
import os, re, subprocess, sys, tomllib
here = os.path.dirname(os.path.abspath(__file__))
app, out = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
tools = os.path.abspath(sys.argv[3]) if len(sys.argv) > 3 else os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(here))), 'AntTools')
sys.path.insert(0, os.path.join(tools, 'release'))
import clean_test
cfg = tomllib.load(open(os.path.join(here, 'clean.toml'), 'rb'))
report = []


def old_loader():
    """the built game in the newer image (a Vulkan 1.3 driver) with 20.04's Vulkan loader (1.2) in front"""
    o = cfg['game_old_loader']
    user = os.path.join(out, 'a folder with spaces', 'user data')
    sub = lambda x: x.replace('{user}', user)
    d = os.path.join(out, 'old-loader')
    os.makedirs(d, exist_ok=True)
    os.makedirs(os.path.dirname(sub(o['log'])), exist_ok=True)
    clean_test.floor_library(cfg, 'libvulkan.so.1', os.path.join(d, 'libvulkan.so.1'))
    img = clean_test._image(cfg['smoke_image'])
    seen = {}
    for name, env in (('its own loader', []), ("20.04's loader", ['-e', 'LD_LIBRARY_PATH=' + d])):
        if os.path.exists(sub(o['log'])):
            os.remove(sub(o['log']))
        cmd = ['podman', 'run', '--rm', '--network=none', '--userns=keep-id', '-v', '%s:%s' % (out, out), '-e', 'HOME=' + out] + env
        for k, v in o['env'].items():
            cmd += ['-e', '%s=%s' % (k, v)]
        r = subprocess.run(cmd + [img, os.path.join(user, cfg['built'])] + [sub(x) for x in o['args']],
                           stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, errors='replace', timeout=60 * o['minutes'])
        log = open(sub(o['log']), errors='replace').read() if os.path.exists(sub(o['log'])) else ''
        m = re.search(o['expect'], log)
        seen[name] = r.returncode == 0 and m and not re.search(o['refuse'], log)
        report.append('  the game with %s: exit %d, %s' % (name, r.returncode, m.group(0) if m else 'no Vulkan device; ' + (r.stdout + log)[-400:].strip()))
    if not seen['its own loader']:
        raise clean_test.Failed("the game doesn't draw in that image at all, so the old-loader step shows nothing")
    if not seen["20.04's loader"]:
        raise clean_test.Failed("the game doesn't start with an old Vulkan loader")


try:
    zig = os.path.join(os.path.dirname(os.path.dirname(here)), 'third_party', 'zig-x86_64-linux-0.17.0', 'zig')
    clean_test.run(app, cfg, os.path.dirname(os.path.dirname(here)), None, report, out,
                   zig=zig if os.path.exists(zig) else None)     # (for a PC without podman's catatonit)
    old_loader()
    report.append('clean check: PASS')
    ok = True
except clean_test.Failed as e:
    report.append('FAILED: %s' % e)
    ok = False
print('\n'.join(report))
sys.exit(0 if ok else 1)
