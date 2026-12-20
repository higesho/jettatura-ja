/* Jettatura 日本語化 (winmm.dll)
 *
 * ゲームは SBCL 2.2.5 (Common Lisp) で作られている。この DLL は
 *   1. winmm.dll の全関数をシステムの winmm.dll に中継する (proxy.c / proxy.asm)
 *   2. gdi32 の SwapBuffers をフックし、最初のフレームでゲームのメインスレッドから
 *      CL:LOAD を呼んで jettatura_jp\boot.lisp を読み込ませる
 * だけを行う。日本語化の中身 (訳の差し替え・日本語フォント描画) はすべて Lisp 側にある。
 *
 * アドレスは固定しない: ランタイムの export (funcall1 など) を名前で引き、
 * CL:LOAD はヒープを名前 "LOAD" とパッケージ番号で検索して見つける。
 */
#include <windows.h>
#include <mmsystem.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <intrin.h>
#include "minhook/include/MinHook.h"

typedef uint64_t lispobj;
void proxy_init(void);

static wchar_t g_dir[MAX_PATH];      /* ゲームのフォルダ (末尾 \ 付き) */
static FILE *g_log;

static void jlog(const char *fmt, ...)
{
    va_list ap;
    if (!g_log) {
        wchar_t p[MAX_PATH];
        swprintf(p, MAX_PATH, L"%lsjettatura_jp\\winmm.log", g_dir);
        g_log = _wfopen(p, L"w");
        if (!g_log) return;
    }
    va_start(ap, fmt); vfprintf(g_log, fmt, ap); va_end(ap);
    fputc('\n', g_log); fflush(g_log);
}

/* ---------- SBCL ランタイム ---------- */
static lispobj (*p_funcall1)(lispobj, lispobj);
static lispobj *(*p_bump_static)(int);
static int *p_tls_index;
static int *p_dynamic_values_bytes;
static uintptr_t *p_dyn_start;
static intptr_t *p_next_free_page;
#define GENCGC_PAGE 0x8000

static int runtime_init(void)
{
    HMODULE m = GetModuleHandleW(NULL);
    p_funcall1 = (void *)GetProcAddress(m, "funcall1");
    p_bump_static = (void *)GetProcAddress(m, "atomic_bump_static_space_free_ptr");
    p_tls_index = (void *)GetProcAddress(m, "sbcl_thread_tls_index");
    p_dynamic_values_bytes = (void *)GetProcAddress(m, "dynamic_values_bytes");
    p_dyn_start = (void *)GetProcAddress(m, "DYNAMIC_SPACE_START");
    p_next_free_page = (void *)GetProcAddress(m, "next_free_page");
    jlog("runtime: funcall1=%p bump=%p tls=%p dvb=%p dyn=%p nfp=%p", p_funcall1, p_bump_static, p_tls_index,
         p_dynamic_values_bytes, p_dyn_start, p_next_free_page);
    return p_funcall1 && p_bump_static && p_tls_index && p_dynamic_values_bytes && p_dyn_start && p_next_free_page;
}

/* 外部呼び出しの中から Lisp に戻る: callback_wrapper_trampoline と同じく、
 * スレッド構造体の csp_around_foreign_call (th-0x78) を 0 にして「Lisp 実行中」にし、
 * pc_around_foreign_call (th+dynamic_values_bytes+0x78) に戻り先を置く。 */
typedef struct { uint8_t *th; uint64_t csp, pc; } lisp_ctx;

static int enter_lisp(lisp_ctx *c, void *ret)
{
    c->th = TlsGetValue(*p_tls_index);
    if (!c->th) return 0;
    c->pc = *(uint64_t *)(c->th + *p_dynamic_values_bytes + 0x78);
    *(uint64_t *)(c->th + *p_dynamic_values_bytes + 0x78) = (uint64_t)ret;
    c->csp = *(uint64_t *)(c->th - 0x78);
    *(uint64_t *)(c->th - 0x78) = 0;
    return 1;
}

static void leave_lisp(lisp_ctx *c)
{
    *(uint64_t *)(c->th - 0x78) = c->csp;
    *(uint64_t *)(c->th + *p_dynamic_values_bytes + 0x78) = c->pc;
}

/* 動的空間で、名前 name・パッケージ番号 pkg のシンボルの関数を探す */
#define WT_BASE_STRING 0xe1
#define WT_SYMBOL 0x2d
#define WT_FDEFN 0x5d
/* [lo,hi) のうち確保済みで読める範囲を順に返す */
static int next_region(uint8_t **cur, uint8_t *hi, uint8_t **rlo, uint8_t **rhi)
{
    MEMORY_BASIC_INFORMATION mb;
    while (*cur < hi && VirtualQuery(*cur, &mb, sizeof mb)) {
        uint8_t *e = (uint8_t *)mb.BaseAddress + mb.RegionSize;
        if (e > hi) e = hi;
        if (mb.State == MEM_COMMIT && !(mb.Protect & (PAGE_NOACCESS | PAGE_GUARD))) {
            *rlo = *cur; *rhi = e; *cur = e; return 1;
        }
        *cur = e;
    }
    return 0;
}

static lispobj find_function(const char *name, int pkg)
{
    size_t len = strlen(name);
    uint8_t *lo = (uint8_t *)*p_dyn_start;
    uint8_t *hi = (uint8_t *)(*p_dyn_start + (uintptr_t)*p_next_free_page * GENCGC_PAGE);
    uint8_t *cur = lo, *a, *b;
    uint64_t *p, *q;
    while (next_region(&cur, hi, &a, &b))
    for (p = (uint64_t *)a; p + 4 <= (uint64_t *)b; p += 2) {
        if ((p[0] & 0xff) != WT_BASE_STRING || p[1] != (uint64_t)len * 2) continue;
        if (memcmp(p + 2, name, len) || ((char *)(p + 2))[len]) continue;
        {
            uint64_t want = (uint64_t)p | 0xf | ((uint64_t)pkg << 48);
            uint8_t *cur2 = lo, *a2, *b2;
            while (next_region(&cur2, hi, &a2, &b2))
            for (q = (uint64_t *)a2 + 4; q + 2 <= (uint64_t *)b2; q++) {
                if (*q != want || (q[-4] & 0xff) != WT_SYMBOL) continue;
                {
                    uint64_t fd = q[1];
                    uint64_t *f;
                    if ((fd & 0xf) != 0xf) continue;
                    f = (uint64_t *)(fd & ~0xfull);
                    if ((f[0] & 0xff) != WT_FDEFN) continue;
                    jlog("found %s: string %p symbol %p fdefn %llx fun %llx", name, p, q - 4, fd, f[2]);
                    return f[2];
                }
            }
        }
    }
    jlog("not found: %s", name);
    return 0;
}

/* 静的空間に UTF-32 の文字列 (simple-character-string) を作る */
#define WT_CHAR_STRING 0xe5
static lispobj make_string(const wchar_t *s)
{
    size_t n = wcslen(s), i;
    int bytes = (int)((16 + 4 * n + 15) & ~15);
    uint64_t *o = (uint64_t *)p_bump_static(bytes);
    uint32_t *d;
    if (!o) return 0;
    o[0] = WT_CHAR_STRING;
    o[1] = (uint64_t)n * 2;
    d = (uint32_t *)(o + 2);
    for (i = 0; i < n; i++) d[i] = s[i];   /* パスは BMP 内とみなす */
    return (lispobj)o | 0xf;
}

static void boot(void *ret)
{
    lisp_ctx c;
    lispobj load, path;
    wchar_t p[MAX_PATH];
    DWORD t0 = GetTickCount();
    if (!runtime_init()) { jlog("runtime exports missing"); return; }
    if (!enter_lisp(&c, ret)) { jlog("not a lisp thread"); return; }
    load = find_function("LOAD", 1);
    jlog("search %lu ms", GetTickCount() - t0);
    swprintf(p, MAX_PATH, L"%lsjettatura_jp\\boot.lisp", g_dir);
    if (load && GetFileAttributesW(p) != INVALID_FILE_ATTRIBUTES && (path = make_string(p))) {
        jlog("LOAD %ls", p);
        p_funcall1(load, path);
        jlog("LOAD returned (%lu ms)", GetTickCount() - t0);
    }
    leave_lisp(&c);
}

/* ---------- SwapBuffers ---------- */
typedef BOOL (WINAPI *SwapBuffers_t)(HDC);
static SwapBuffers_t o_SwapBuffers;
static volatile LONG g_booted;

static int g_isgame;

/* Lisp のスレッドから最初に呼ばれた時点で boot.lisp を読む */
static void maybe_boot(void *ret)
{
    static int *tls;
    if (!g_isgame || g_booted) return;
    if (!tls) tls = (void *)GetProcAddress(GetModuleHandleW(NULL), "sbcl_thread_tls_index");
    if (!tls || !TlsGetValue(*tls)) return;
    if (InterlockedExchange(&g_booted, 1) == 0) boot(ret);
}

static BOOL WINAPI h_SwapBuffers(HDC dc)
{
    maybe_boot(_ReturnAddress());
    return o_SwapBuffers(dc);
}

/* SDL は初期化時に Lisp のメインスレッドから timeBeginPeriod / timeGetTime を呼ぶ。
 * 手配書などの文字列が作られる前なので、ここで boot する。 */
#include "proxy.h"
MMRESULT WINAPI j_timeBeginPeriod(UINT p)
{
    maybe_boot(_ReturnAddress());
    return ((MMRESULT (WINAPI *)(UINT))PF_timeBeginPeriod)(p);
}
MMRESULT WINAPI j_timeEndPeriod(UINT p)
{
    return ((MMRESULT (WINAPI *)(UINT))PF_timeEndPeriod)(p);
}
DWORD WINAPI j_timeGetTime(void)
{
    maybe_boot(_ReturnAddress());
    return ((DWORD (WINAPI *)(void))PF_timeGetTime)();
}

static void install(void)
{
    HMODULE g = LoadLibraryW(L"gdi32.dll");
    void *f = g ? (void *)GetProcAddress(g, "SwapBuffers") : NULL;
    if (!f) { jlog("no SwapBuffers"); return; }
    if (MH_Initialize() != MH_OK) return;
    if (MH_CreateHook(f, h_SwapBuffers, (void **)&o_SwapBuffers) == MH_OK && MH_EnableHook(f) == MH_OK)
        jlog("hooked SwapBuffers %p", f);
}

static int is_game(void)
{
    /* SBCL ランタイムの export があるときだけ働く (他の exe に読まれたら中継だけする) */
    return GetProcAddress(GetModuleHandleW(NULL), "funcall1") != NULL;
}

BOOL WINAPI DllMain(HINSTANCE h, DWORD r, LPVOID v)
{
    if (r == DLL_PROCESS_ATTACH) {
        wchar_t *s;
        DisableThreadLibraryCalls(h);
        proxy_init();
        GetModuleFileNameW(h, g_dir, MAX_PATH);
        s = wcsrchr(g_dir, L'\\');
        if (s) s[1] = 0;
        g_isgame = is_game();
        if (g_isgame) install();
    }
    return TRUE;
}
