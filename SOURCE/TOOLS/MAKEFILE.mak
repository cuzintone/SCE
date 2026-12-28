APP = MYAPP.EXE
SRC = MYAPP.PAS
INC = VERSION.INC
GEN = BUILDGEN.EXE

# Default target: just build with current version
$(APP): $(SRC) $(INC)
	tpc $(SRC)

# Generate a new build number
$(INC):
	$(GEN) -new

# Force a full release build (increments build number)
release:
	$(GEN) -new
	tpc $(SRC)

clean:
	del $(APP)
	del $(INC)
	del buildnum.dat
