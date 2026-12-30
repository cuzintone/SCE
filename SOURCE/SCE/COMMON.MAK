
#
# System Configuration Editor
# Common build rules
# Borland MAKE 3.6
#

.swap

# ------------------------------------------------------------
# Project directories
# ------------------------------------------------------------

!ifndef PROGFLDR
PROGFLDR=C:\PROJECTS\SCE
!endif

PROGROOT=$(PROGFLDR)\SOURCE\SCE
BIN=$(PROGFLDR)\BIN
DOCDIR=$(PROGFLDR)\DOCS
TOOLDIR=$(PROGFLDR)\SOURCE\TOOLS
TESTDIR=$(PROGFLDR)\SOURCE\TEST
DEVDIR=$(PROGFLDR)\SOURCE\DEVEL
DISTDIR=$(PROGFLDR)\DIST
FDPKGDIR=$(PROGFLDR)\FDPKG

# ------------------------------------------------------------
# Distribution tools
# ------------------------------------------------------------

!ifndef ARCTOOL
ARCTOOL=C:\PKZIP
!endif

ARC=$(ARCTOOL)\PKZIP.EXE
ARCOPTIONS=

# ------------------------------------------------------------
# Compiler output directories
# ------------------------------------------------------------

TPUROOT=$(PROGROOT)\TPU
LOGROOT=$(PROGROOT)\LOG

TPUDIR=$(TPUROOT)\$(COMPILER)
LOGDIR=$(LOGROOT)\$(COMPILER)

# ------------------------------------------------------------
# Compiler options
# ------------------------------------------------------------

PCONFIG=-T$(TPROOT)\BIN
PRODOPTS=$(PCOPTIONS) $(PCONFIG) -DNOLOG -E$(TPUDIR)
LOGOPTS=$(PCOPTIONS) $(PCONFIG) -E$(LOGDIR)

# ------------------------------------------------------------
# Build number generator
# ------------------------------------------------------------

BUILDGEN=$(TOOLDIR)\BUILDGEN.EXE
VERSION=$(PROGROOT)\VERSION.INC

# ------------------------------------------------------------
# Application
# ------------------------------------------------------------

SRC=SE.PAS
EXE=SE.EXE

# ------------------------------------------------------------
# Distribution source files
#
# Split into groups to avoid DOS command-line length limits.
# ------------------------------------------------------------

PKGSRC1=SE.PAS SECONST.PAS SEUTIL.PAS GETOPT.PAS
PKGSRC2=TOOLS.PAS HEAPVIEW.PAS EVENTLOG.PAS SEUI.PAS
PKGSRC3=SEDLGS.PAS SEFILES.PAS SEHINTS.PAS SEOPTS.PAS

PKGBLD=MAKEFILE.BP MAKEFILE.TP7 COMMON.MAK VERSION.INC

PKGDOC=$(PROGFLDR)\README.MD $(PROGFLDR)\COPYING

# ------------------------------------------------------------
# Default build
# ------------------------------------------------------------

all: directories
  $(PC) -M $(PRODOPTS) $(SRC)
  @copy $(TPUDIR)\$(EXE) $(BIN)\$(EXE) > nul

# ------------------------------------------------------------
# Create output directories
# ------------------------------------------------------------

directories:
  @if not exist $(BIN)\NUL md $(BIN)
  @if not exist $(TPUROOT)\NUL md $(TPUROOT)
  @if not exist $(TPUDIR)\NUL md $(TPUDIR)
  @if not exist $(LOGROOT)\NUL md $(LOGROOT)
  @if not exist $(LOGDIR)\NUL md $(LOGDIR)

# ------------------------------------------------------------
# Complete production rebuild
# ------------------------------------------------------------

build: directories
  $(PC) -B $(PRODOPTS) $(SRC)
  @copy $(TPUDIR)\$(EXE) $(BIN)\$(EXE) > nul

# ------------------------------------------------------------
# Logging-enabled builds
# ------------------------------------------------------------

logging: directories
  $(PC) -M $(LOGOPTS) $(SRC)

logbuild: directories
  $(PC) -B $(LOGOPTS) $(SRC)

# ------------------------------------------------------------
# Compatibility target
# ------------------------------------------------------------

depend: all

# ------------------------------------------------------------
# Build information
# ------------------------------------------------------------

buildgen:
  cd $(TOOLDIR)
  $(PC) -B $(PCOPTIONS) $(PCONFIG) BUILDGEN.PAS
  cd $(PROGROOT)

buildnum: buildgen
  cd $(TOOLDIR)
  $(BUILDGEN) -new
  @copy VERSION.INC $(VERSION) > nul
  cd $(PROGROOT)

# ------------------------------------------------------------
# Standard distribution package
# ------------------------------------------------------------

distpkg: all stdpack

# Package the existing production executable and source.
# Does not invoke the compiler.

stdpack:
  @echo Creating distribution archives...
  @if not exist $(DISTDIR)\NUL md $(DISTDIR)
  @if exist $(DISTDIR)\SE.ZIP del $(DISTDIR)\SE.ZIP
  @if exist $(DISTDIR)\SOURCES.ZIP del $(DISTDIR)\SOURCES.ZIP
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SE.ZIP $(BIN)\$(EXE)
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SE.ZIP $(PKGDOC) SCE.LSM
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SOURCES.ZIP $(PKGSRC1)
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SOURCES.ZIP $(PKGSRC2)
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SOURCES.ZIP $(PKGSRC3)
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SOURCES.ZIP $(PKGBLD)
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SOURCES.ZIP $(PKGDOC)

# ------------------------------------------------------------
# FreeDOS package directories
# ------------------------------------------------------------

fddirs:
  @if not exist $(FDPKGDIR)\NUL md $(FDPKGDIR)
  @if not exist $(FDPKGDIR)\APPINFO\NUL md $(FDPKGDIR)\APPINFO
  @if not exist $(FDPKGDIR)\EDIT\NUL md $(FDPKGDIR)\EDIT
  @if not exist $(FDPKGDIR)\EDIT\SCE\NUL md $(FDPKGDIR)\EDIT\SCE
  @if not exist $(FDPKGDIR)\SOURCE\NUL md $(FDPKGDIR)\SOURCE
  @if not exist $(FDPKGDIR)\SOURCE\SCE\NUL md $(FDPKGDIR)\SOURCE\SCE

# ------------------------------------------------------------
# FreeDOS distribution package
# ------------------------------------------------------------

fdpkg: distpkg fdpack

# Package existing distribution files.
# Does not invoke the compiler.

fdpack: fddirs
  @echo Creating FreeDOS package...
  @copy SCE.LSM $(FDPKGDIR)\APPINFO > nul
  @copy $(BIN)\$(EXE) $(FDPKGDIR)\EDIT\SCE > nul
  @copy $(PROGFLDR)\README.MD $(FDPKGDIR)\EDIT\SCE > nul
  @copy $(PROGFLDR)\COPYING $(FDPKGDIR)\EDIT\SCE > nul
  @copy $(DISTDIR)\SOURCES.ZIP $(FDPKGDIR)\SOURCE\SCE > nul
  @if exist $(DISTDIR)\SCE.ZIP del $(DISTDIR)\SCE.ZIP
  cd $(FDPKGDIR)
  $(ARC) $(ARCOPTIONS) $(DISTDIR)\SCE.ZIP *.* -RP
  cd $(PROGROOT)

# ------------------------------------------------------------
# Complete release
#
# Generate build information, rebuild once and package.
# ------------------------------------------------------------

release: buildnum build stdpack fdpack

# ------------------------------------------------------------
# Distribution cleanup
# ------------------------------------------------------------

distclean:
  @echo Cleaning distribution output...
  @if exist $(DISTDIR)\SE.ZIP del $(DISTDIR)\SE.ZIP
  @if exist $(DISTDIR)\SOURCES.ZIP del $(DISTDIR)\SOURCES.ZIP
  @if exist $(DISTDIR)\SCE.ZIP del $(DISTDIR)\SCE.ZIP
  @if exist $(FDPKGDIR)\NUL deltree /y $(FDPKGDIR)
  @echo Distribution cleanup complete.

# ------------------------------------------------------------
# Compiler cleanup
# ------------------------------------------------------------

clean:
  @echo Cleaning $(COMPILER) compiler output...
  @if exist $(TPUDIR)\*.TPU del $(TPUDIR)\*.TPU
  @if exist $(TPUDIR)\*.TPP del $(TPUDIR)\*.TPP
  @if exist $(TPUDIR)\*.EXE del $(TPUDIR)\*.EXE
  @if exist $(TPUDIR)\*.MAP del $(TPUDIR)\*.MAP
  @if exist $(LOGDIR)\*.TPU del $(LOGDIR)\*.TPU
  @if exist $(LOGDIR)\*.TPP del $(LOGDIR)\*.TPP
  @if exist $(LOGDIR)\*.EXE del $(LOGDIR)\*.EXE
  @if exist $(LOGDIR)\*.MAP del $(LOGDIR)\*.MAP
  @if exist $(BIN)\$(EXE) del $(BIN)\$(EXE)
  @echo Cleanup complete.
