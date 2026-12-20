@echo off
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvarsall.bat" x64 >nul || exit /b 1
cd /d "%~dp0"
rem build.bat      : release winmm.dll (build\release)
rem build.bat test : test build (build\test); never distribute
set O=build\release
set DEF=
if "%1"=="test" (
  set O=build\test
  set DEF=/DJJP_TEST
)
if not exist %O% mkdir %O%
rc /nologo /fo %O%\jjp.res jjp.rc || exit /b 1
ml64 /nologo /c /Fo%O%\proxy_asm.obj proxy.asm || exit /b 1
cl /nologo /O2 /W3 /D_CRT_SECURE_NO_WARNINGS /utf-8 /LD /MT %DEF% /Fo%O%\ jjp.c proxy.c minhook\src\hook.c minhook\src\buffer.c minhook\src\trampoline.c minhook\src\hde\hde64.c %O%\proxy_asm.obj %O%\jjp.res /link /DEF:winmm.def /OUT:%O%\winmm.dll /IMPLIB:%O%\winmm.lib || exit /b 1
echo BUILD OK %O%\winmm.dll
