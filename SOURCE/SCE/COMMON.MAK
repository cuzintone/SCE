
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
# Application
# ------------------------------------------------------------

SRC=SE.PAS
EXE=SE.EXE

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
