#!/usr/bin/env python3
"""Elevator Action (Taito, 1983) - builds the commented sources and the PC Engine port from your own ROMs.
가지고 있는 롬으로 한글 주석 소스와 PC엔진판을 만든다.

    python3 build.py elevator.zip            arcade sources + PC Engine source and ROM / 전부
    python3 build.py elevator.zip --arcade   arcade sources only / 아케이드 소스만
    python3 build.py elevator.zip --lab      everything, plus the analysis tools in build/lab / 분석 도구까지

elevator.zip can also be a folder. / zip 대신 폴더도 된다.
"""
import hashlib, os, shutil, subprocess, sys, zipfile
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, 'build')
ROMS = [  # name, size, SHA-1, part
    ('ba3__01.2764.ic1', 8192, 'b4341d2c87285d7a3d1773e2d94b3f621ebb4489', 'main'),
    ('ba3__02.2764.ic2', 8192, '9dff36dcaf43a2403b9a3497512dfec228144a7c', 'main'),
    ('ba3__03-1.2764.ic3', 8192, '0f324c3adec27fcfebd779328db6f1da6cc8d227', 'main'),
    ('ba3__04-1.2764.ic6', 8192, 'ae41e0089c7f445fa271f6af7e141b112f0009e6', 'main'),
    ('ba3__09.2732.ic70', 4096, 'abb916d675ee85032697d656121d4f525202cab3', 'snd'),
    ('ba3__10.2732.ic71', 4096, '9970fba3afeaaaa7fd217f0704fb9df9cf13cf65', 'snd'),
    ('ba3__11.mc68705p3.ic24', 2048, '4c8f5d926ae2bec8fcb70692125b9e1c863166c6', 'mcu'),
    ('ba3__05.2764.ic4', 8192, '122369a0fc901b0a60a3fb3b3646427beb1cd0c6', 'gfx'),
    ('ba3__06.2764.ic5', 8192, 'd18df5a5d054a35d20da04a3f35cf005387a1de4', 'gfx'),
    ('ba3__07.2764.ic9', 8192, '7815df72f0d7a5752628986ec97de96fa764699e', 'gfx'),
    ('ba3__08.2764.ic10', 8192, '2c2d4f82a4e6aa72510337ee330d8c22098a0944', 'gfx'),
    ('eb16.ic22', 256, 'd233f1bf8a3e6cd876853ffd721b9b64c61c9047', 'prom'),
]
PCE_SHA1 = '9757f88f33df8ccfbea4dadd4cacae6ee341870b'
SIZES = {r[1] for r in ROMS}

def sha1(b): return hashlib.sha1(b).hexdigest()

def load(path):
    """Files are found by SHA-1, so their names do not matter."""
    found = {}
    if os.path.isdir(path):
        for d, _, fs in os.walk(path):
            for f in fs:
                p = os.path.join(d, f)
                if os.path.getsize(p) in SIZES:
                    with open(p, 'rb') as h: b = h.read()
                    found[sha1(b)] = b
    elif zipfile.is_zipfile(path):
        with zipfile.ZipFile(path) as z:
            for i in z.infolist():
                if i.file_size in SIZES: b = z.read(i); found[sha1(b)] = b
    else: sys.exit('Not a zip or folder / zip 이나 폴더가 아닙니다: ' + path)
    miss = [r[0] for r in ROMS if r[2] not in found and r[3] != 'prom']
    if miss: sys.exit('Missing or different ROMs / 없거나 내용이 다른 롬:\n  ' + '\n  '.join(miss))
    return found

def write(p, b):
    os.makedirs(os.path.dirname(p), exist_ok=True)
    with open(p, 'wb') as h: h.write(b)

def lacking(*tools):
    return [t for t in tools if not shutil.which(t)]

def arcade(found):
    A = os.path.join(OUT, 'arcade'); os.makedirs(A, exist_ok=True)
    for part in ('main', 'snd', 'mcu', 'gfx'):
        write(os.path.join(A, part + '.bin'), b''.join(found[r[2]] for r in ROMS if r[3] == part))
    env = dict(os.environ, EA_BUILD=A, PYTHONUTF8='1')
    tool = lambda n: os.path.join(HERE, 'arcade', n)
    for args in ([tool('gen.py'), 'main', 'elevator_main.asm'], [tool('gen.py'), 'snd', 'elevator_sound.asm'],
                 [tool('gmcu.py'), 'elevator_mcu.asm']):
        subprocess.run([sys.executable] + args, cwd=A, env=env, check=True, stdout=subprocess.DEVNULL)
        print('build/arcade/' + args[-1])
    lack = lacking('pasmo', 'dasm')
    if lack:
        print('  Not verified: install %s to reassemble. / %s 이(가) 없어 다시 조립해 보지 않았습니다.' % ((', '.join(lack),) * 2)); return A
    run = lambda *a: subprocess.run(a, cwd=A, check=True, stdout=subprocess.DEVNULL)
    run('pasmo', '--bin', 'elevator_main.asm', 'main_new.bin')
    run('pasmo', '--bin', 'elevator_sound.asm', 'snd_new.bin')
    run('dasm', 'elevator_mcu.asm', '-f3', '-omcu_new.bin')
    img = {}
    for part in ('main', 'snd', 'mcu'):
        with open(os.path.join(A, part + '_new.bin'), 'rb') as h: img[part] = h.read()
    img['mcu'] = bytes(128) + img['mcu']      # 000h-07Fh is I/O and RAM / 포트와 램 자리
    pos = dict.fromkeys(img, 0); ok = True
    for name, size, want, part in ROMS:
        if part not in img: continue
        same = sha1(img[part][pos[part]:pos[part] + size]) == want; pos[part] += size
        ok &= same; print('  %-24s %s' % (name, 'OK' if same else 'DIFFERENT / 다름'))
    if not ok: sys.exit(1)
    print('  All 7 program ROMs match. / 프로그램 롬 일곱 개가 원본과 같습니다.')
    return A

def pce(found, A):
    try: import numpy  # noqa
    except ImportError: sys.exit('The PC Engine version needs numpy. / PC엔진판에는 numpy 가 필요합니다: pip install numpy')
    if lacking('ca65', 'ld65'): sys.exit('The PC Engine version needs ca65 and ld65 (cc65). / PC엔진판에는 cc65 가 필요합니다.')
    W = os.path.join(OUT, 'pce'); shutil.rmtree(W, ignore_errors=True)
    shutil.copytree(os.path.join(HERE, 'pce'), W); os.makedirs(W + '/gen'); os.makedirs(W + '/build')
    R = os.path.join(W, 'roms_in')
    for n, _, h, _ in ROMS:
        if h in found: write(os.path.join(R, n), found[h])
    env = dict(os.environ, EA_SRC=A, EA_ROM=R, PYTHONUTF8='1')
    run = lambda *a: subprocess.run(a, cwd=W, env=env, check=True, stdout=subprocess.DEVNULL)
    for t in ('gfx.py', 'conv.py', 'digsnd.py', 'convsnd.py'): run(sys.executable, 'tools/' + t)
    run('ca65', '-g', '-I', 'src', '-I', 'gen', '-o', 'build/hal.o', 'src/hal.s')
    run('ld65', '-C', 'tools/link.cfg', '-m', 'build/ea.map', '-Ln', 'build/ea.lbl', '-o', 'build/x',
        'build/hal.o', 'build/main.o', 'build/snd.o')
    run(sys.executable, 'tools/mkrom.py', 'build/ea.pce')
    with open(W + '/build/ea.pce', 'rb') as h: rom = h.read()
    name = 'Elevator_Action_PCE_v1.0.pce'; write(os.path.join(OUT, name), rom)
    same = sha1(rom) == PCE_SHA1
    print('build/%s  %s' % (name, 'OK (v1.0)' if same else 'differs from the released v1.0 / 배포한 v1.0 과 다름'))
    S = os.path.join(OUT, 'pce_source'); run(sys.executable, 'tools/mksrc.py', S)
    for d in ('obj',): os.makedirs(os.path.join(S, d), exist_ok=True)
    for f in ('video', 'game', 'sound', 'data'):
        subprocess.run(['ca65', '-g', '--bin-include-dir', '.', '-I', '.', '-o', 'obj/%s.o' % f, f + '.s'], cwd=S, check=True)
    subprocess.run(['ld65', '-C', 'elevator.cfg', '-o', 'obj/check.pce'] + ['obj/%s.o' % f for f in ('video', 'game', 'sound', 'data')], cwd=S, check=True)
    with open(S + '/obj/check.pce', 'rb') as h: same2 = h.read() == rom
    print('build/pce_source/  ' + ('OK, rebuilds the same ROM / 같은 롬이 나옴' if same2 else 'DIFFERENT / 다름'))
    if not same2: sys.exit(1)

def lab(found, A):
    if lacking('gcc'): sys.exit('The analysis tools need gcc. / 분석 도구에는 gcc 가 필요합니다.')
    if not any(r[3] == 'prom' and r[2] in found for r in ROMS): sys.exit('The analysis tools need eb16.ic22. / 분석 도구에는 eb16.ic22 가 필요합니다.')
    L = os.path.join(OUT, 'lab'); shutil.rmtree(L, ignore_errors=True)
    shutil.copytree(os.path.join(HERE, 'arcade'), L); shutil.copytree(os.path.join(HERE, 'analysis_tools'), L, dirs_exist_ok=True)
    for f in ('main', 'snd', 'mcu', 'gfx'): shutil.copy(os.path.join(A, f + '.bin'), L)
    for n, _, h, p in ROMS:
        if p == 'prom': write(L + '/roms/elevator/' + n, found[h])
    os.makedirs(L + '/ref/src'); shutil.copy(A + '/elevator_main.asm', L + '/ref/src/'); os.makedirs(L + '/x')
    for c, o in (('emu/ea.c', 'emu/ea.so'), ('emu/ea_t.c', 'emu/ea_t.so'), ('pce_test/pcemu.c', 'pce_test/pcemu.so')):
        subprocess.run(['gcc', '-O2', '-w', '-shared', '-fPIC', '-o', o, c, '-lm'], cwd=L, check=True)
    print('build/lab/  ready / 준비됨')

def main():
    a = [x for x in sys.argv[1:] if not x.startswith('--')]; o = set(sys.argv[1:]) - set(a)
    if len(a) != 1 or o - {'--arcade', '--lab'}: sys.exit(__doc__)
    found = load(a[0]); A = arcade(found)
    if '--arcade' in o: return
    pce(found, A)
    if '--lab' in o: lab(found, A)

if __name__ == '__main__': main()
