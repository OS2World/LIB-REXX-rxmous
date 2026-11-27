# Makefile.wat - OpenWatcom 2.0 build for Rxmous 1.01
# Run from project root:  wmake -f Makefile.wat
# Full build with log:    compile_wat.cmd
#
# Output:  dll\rxmous.dll   32-bit OS/2 REXX DLL

.ERASE

CC    = wcc386
WLINK = wlink

OS2TK = C:\OS2TK45

CFLAGS = -bt=os2 -mf -5 -fpi -Oaxt -W3 -ze -I=$(OS2TK)\h

all: directories dll\rxmous.dll .SYMBOLIC

directories: .SYMBOLIC
    @if not exist dll md dll
    @if not exist lib md lib

dll\rxmous.obj: src\rxmous.c dll\rxmous.lnk
    $(CC) $(CFLAGS) -fo=$@ src\rxmous.c

dll\rxmous.dll: dll\rxmous.obj dll\rxmous.lnk
    $(WLINK) @dll\rxmous.lnk

clean: .SYMBOLIC
    @if exist dll\*.obj del dll\*.obj
    @if exist dll\*.map del dll\*.map
    @if exist dll\*.dll del dll\*.dll
