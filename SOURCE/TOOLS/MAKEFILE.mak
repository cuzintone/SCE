
#
# System Configuration Editor
# Build number generator
# Borland MAKE 3.6
#

.swap

!ifndef TPROOT
TPROOT=C:\BORLAND\BP
!endif

!ifndef PC
PC=$(TPROOT)\BIN\BPC.EXE
!endif

!ifndef PCOPTIONS
PCOPTIONS=-CD
!endif

PCONFIG=-T$(TPROOT)\BIN

# ------------------------------------------------------------
# Default build
# ------------------------------------------------------------

all:
  $(PC) -M $(PCOPTIONS) $(PCONFIG) BUILDGEN.PAS

# ------------------------------------------------------------
# Complete rebuild
# ------------------------------------------------------------

build:
  $(PC) -B $(PCOPTIONS) $(PCONFIG) BUILDGEN.PAS

# ------------------------------------------------------------
# Regenerate existing build information
# ------------------------------------------------------------

version: all
  BUILDGEN.EXE

# ------------------------------------------------------------
# Generate new build information
# ------------------------------------------------------------

new: all
  BUILDGEN.EXE -new

# ------------------------------------------------------------
# Cleanup
# ------------------------------------------------------------

clean:
  @if exist BUILDGEN.EXE del BUILDGEN.EXE
  @if exist BUILDNUM.TPU del BUILDNUM.TPU
  @if exist BUILDGEN.MAP del BUILDGEN.MAP
