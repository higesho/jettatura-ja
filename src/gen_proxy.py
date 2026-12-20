# src/proxy.c, src/proxy.asm, src/winmm.def を作る: システムの winmm.dll（64 ビット = System32）の全関数を中継する
import os, pefile
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..'))
p = pefile.PE(r'C:\Windows\System32\winmm.dll')
syms = [(e.ordinal, e.name.decode() if e.name else None) for e in p.DIRECTORY_ENTRY_EXPORT.symbols]
names = [n for o, n in syms if n]
noname = [o for o, n in syms if not n]
# jjp.c が自前で受ける関数（Lisp のメインスレッドから最初に呼ばれた時点で boot する）
CUSTOM = ['timeBeginPeriod', 'timeGetTime', 'timeEndPeriod']
C = ['/* winmm.dll の代理: システムの winmm.dll（System32）の全関数を中継する（tools/gen_proxy.py で生成） */',
     '#include <windows.h>', '', 'void *pf_tbl[%d];' % (len(names) + len(noname)), 'static const char *pf_names[] = {']
C += ['    "%s",' % n for n in names]
C += ['};', '', 'void proxy_init(void)', '{', '    char path[MAX_PATH];', '    UINT n = GetSystemDirectoryA(path, MAX_PATH);',
      '    HMODULE h;', '    int i;', '    lstrcpyA(path + n, "\\\\winmm.dll");', '    h = LoadLibraryA(path);', '    if (!h) return;',
      '    for (i = 0; i < %d; i++) pf_tbl[i] = (void *)GetProcAddress(h, pf_names[i]);' % len(names)]
C += ['    pf_tbl[%d] = (void *)GetProcAddress(h, MAKEINTRESOURCEA(%d));' % (len(names) + k, o) for k, o in enumerate(noname)]
C += ['}', '']
A = ['; tools/gen_proxy.py で生成', 'EXTERN pf_tbl:QWORD', '.code']
for i, n in enumerate(names):
    if n in CUSTOM: continue
    A += ['p_%s PROC' % n, '    jmp QWORD PTR [pf_tbl + %d]' % (8 * i), 'p_%s ENDP' % n]
for k, o in enumerate(noname):
    A += ['p_ord%d PROC' % o, '    jmp QWORD PTR [pf_tbl + %d]' % (8 * (len(names) + k)), 'p_ord%d ENDP' % o]
A += ['END', '']
D = 'LIBRARY winmm\nEXPORTS\n' + ''.join('    %s=%s_%s\n' % (n, 'j' if n in CUSTOM else 'p', n) for n in names) + ''.join('    p_ord%d @%d NONAME\n' % (o, o) for o in noname)
open(os.path.join(ROOT, 'src', 'proxy.c'), 'w', encoding='utf-8').write('\n'.join(C))
open(os.path.join(ROOT, 'src', 'proxy.asm'), 'w').write('\n'.join(A))
open(os.path.join(ROOT, 'src', 'winmm.def'), 'w').write(D)
open(os.path.join(ROOT, 'src', 'proxy.h'), 'w', encoding='utf-8').write('/* tools/gen_proxy.py で生成 */\nextern void *pf_tbl[];\n' + ''.join('#define PF_%s pf_tbl[%d]\n' % (n, names.index(n)) for n in CUSTOM))
print(len(names), 'named functions;', len(noname), 'ordinal-only:', noname)
