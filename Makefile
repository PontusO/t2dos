# T2DOS build: cross compiler on the PC, userland binaries into an SD card image tree (root/)
CC_HOST = src/compiler/cc
PROGS = $(patsubst src/userland/%.c,root/bin/%.bin,$(wildcard src/userland/*.c))
BINUTILS = nm ar objdump
BIN_BINS = $(patsubst %,root/bin/%.bin,$(BINUTILS))
HOST_BINS = $(patsubst %,build/host/%,$(BINUTILS))
all: $(CC_HOST) root/bin/cc.bin $(PROGS) $(BIN_BINS) build/host/as root/bin/as.bin build/host/ld root/bin/ld.bin build/host/kiln root/bin/kiln.bin root/bin/editk.bin root/bin/echok.bin root/bin/wck.bin root/bin/catk.bin root/bin/headk.bin root/bin/tailk.bin root/bin/cmpk.bin root/bin/writek.bin root/bin/hexdumpk.bin root/bin/grepk.bin root/bin/cpk.bin root/bin/mvk.bin root/bin/rmdirk.bin root/bin/freek.bin root/bin/mkdirk.bin root/bin/rmk.bin root/bin/lsk.bin root/lib/sys.h root/lib/net.c root/lib/mtab.c root/lib/t2obj.h root/lib/t2obj.c root/lib/math.h root/bin/basic.bin basic_examples build/lib/libt2.a build/lib/libt2o.a
# Board binaries: src/compiler/cc compiles to assembly and runs build/host/as and build/host/ld
# itself (temporary files in /tmp). TOOLS is what every such build needs.
TOOLS = $(CC_HOST) build/host/as build/host/ld sys.h
# CCBIN source flags: sources to $@. OPT=-O builds with the peephole optimizer.
OPT =
define CCBIN
	@mkdir -p root/bin
	./$(CC_HOST) $(OPT) $(2) -o $@ $(1)
endef
# the compiler's own sources: one file per stage (src/compiler/cc.h holds what they share).
# Adding a file lands here free, but Makefile.board's /src/cc.bin line and the
# check_make plan-board fixture list them too - update those as well (--pc fails on drift).
CC_SRC = $(sort $(wildcard src/compiler/*.c))
# gcc finds sys.h through -I .; T2CC resolves it against the current directory (the repo root)
$(CC_HOST): $(CC_SRC) sys.h
	gcc -O2 -w -I . -I src/compiler -o $@ $(CC_SRC)
root/bin/cc.bin: $(CC_SRC) $(TOOLS)
	@mkdir -p root/lib root/src
	$(call CCBIN,$(CC_SRC),-I src/compiler)
root/bin/%.bin: src/userland/%.c $(TOOLS) src/lib/net.c src/lib/mtab.c
	$(call CCBIN,$<,-I src/lib)
# binutils: host builds for the PC (tests) and board builds with src/compiler/cc
build/host/%: src/binutils/%.c src/lib/t2obj.h src/lib/t2obj.c
	@mkdir -p build/host
	gcc -O2 -w -I src/lib -I . -o $@ $<
root/bin/%.bin: src/binutils/%.c $(TOOLS) src/lib/t2obj.h src/lib/t2obj.c
	$(call CCBIN,$<,-I src/lib)
# BASIC: several files in src/basic/ (pcsys.c is the PC test build's shim, not part of it); cc takes
# one -I, so basic sources find sys.h in the current directory (the repo root)
BASIC_SRC = $(sort $(filter-out src/basic/pcsys.c,$(wildcard src/basic/*.c)))
root/bin/basic.bin: $(BASIC_SRC) src/basic/basic.h $(TOOLS)
	$(call CCBIN,$(BASIC_SRC),-I src/basic)
# example programs: examples/basic/*.bas into root/src/basic/
BASIC_EX = $(patsubst examples/basic/%,root/src/basic/%,$(wildcard examples/basic/*.bas))
basic_examples: $(BASIC_EX)
root/src/basic/%.bas: examples/basic/%.bas
	@mkdir -p root/src/basic && cp $< $@
.PHONY: basic_examples
# the assembler: same pattern, source in src/assembler/
build/host/as: src/assembler/as.c src/lib/t2obj.h src/lib/t2obj.c
	@mkdir -p build/host
	gcc -O2 -w -I src/lib -I . -o $@ src/assembler/as.c
root/bin/as.bin: src/assembler/as.c $(TOOLS) src/lib/t2obj.h src/lib/t2obj.c
	$(call CCBIN,src/assembler/as.c,-I src/lib)
# the linker: same pattern, source in src/linker/
build/host/ld: src/linker/ld.c src/lib/t2obj.h src/lib/t2obj.c
	@mkdir -p build/host
	gcc -O2 -w -I src/lib -I . -o $@ src/linker/ld.c
root/bin/ld.bin: src/linker/ld.c $(TOOLS) src/lib/t2obj.h src/lib/t2obj.c
	$(call CCBIN,src/linker/ld.c,-I src/lib)
# the kiln compiler: a host build for the PC (tools/check_kiln.py drives it) and a board
# build with src/compiler/cc, which is what proves src/kiln stays in the subset cc
# compiles. Adding a file to src/kiln lands here free.
# kiln.bin is always built with -O: its code runs from SRAM and the plain build
# (378 KB of code) was close to all the SRAM a program gets; -O gives 242 KB.
# Makefile.board, check_toolchain.py's SELFHOST_FLAGS and check_make.py's
# plan-board fixture carry the same flag.
KILN_SRC = $(sort $(wildcard src/kiln/*.c))
# the prelude: prelude.kiln is the source, prelude_img.c the committed generated
# image (the board build has no python, so the generated file is what compiles
# there). make regenerates it when the source moves; make check diffs a fresh
# run against the committed file.
src/kiln/prelude_img.c: src/kiln/prelude.kiln tools/genprelude.py
	python3 tools/genprelude.py $< $@
build/host/kiln: $(KILN_SRC) src/kiln/kiln.h src/kiln/prelude_img.c
	@mkdir -p build/host
	gcc -O2 -w -I . -I src/kiln -o $@ $(KILN_SRC)
root/bin/kiln.bin: $(KILN_SRC) src/kiln/kiln.h src/kiln/prelude_img.c $(TOOLS)
	$(call CCBIN,$(KILN_SRC),-O -I src/kiln)
# the editor port (phase 4b1): built by the HOST kiln - PC parity only, the board
# build (and the --selfhost entry) is 4b2's. check_edit's port leg auto-grows as
# this joins the tree, which is why it rides in all.
root/bin/editk.bin: src/kiln/apps/edit.kiln src/kiln/prelude.kiln build/host/kiln
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/edit.kiln
# the command ports (phase 18): same ride as editk - built by the HOST kiln,
# graded against the C tool's blessed goldens by tools/check_ports.py. A port
# is a NEW rootfs entry beside its C tool (law 5): echo.bin and wc.bin keep
# their names and their bytes.
root/bin/echok.bin: src/kiln/apps/echok.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/echok.kiln -lt2
root/bin/wck.bin: src/kiln/apps/wck.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/wck.kiln -lt2
root/bin/catk.bin: src/kiln/apps/catk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/catk.kiln -lt2
root/bin/headk.bin: src/kiln/apps/headk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/headk.kiln -lt2
root/bin/tailk.bin: src/kiln/apps/tailk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/tailk.kiln -lt2
root/bin/cmpk.bin: src/kiln/apps/cmpk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/cmpk.kiln -lt2
root/bin/writek.bin: src/kiln/apps/writek.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/writek.kiln -lt2
root/bin/hexdumpk.bin: src/kiln/apps/hexdumpk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/hexdumpk.kiln -lt2
root/bin/grepk.bin: src/kiln/apps/grepk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/grepk.kiln -lt2
root/bin/cpk.bin: src/kiln/apps/cpk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/cpk.kiln -lt2
# the wave-2 filesystem ports (phase 19): the same ride as the wave-1 ports
# the first library-linked ports (phase 20 t8): -lt2 resolves build/lib/libt2.a
# the way a user's build does, and the app face (full prelude + kargc/kargv)
# makes the members' undefined names land in THIS image.
root/bin/mvk.bin: src/kiln/apps/mvk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/mvk.kiln -lt2
root/bin/rmdirk.bin: src/kiln/apps/rmdirk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/rmdirk.kiln -lt2
root/bin/freek.bin: src/kiln/apps/freek.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/freek.kiln -lt2
root/bin/mkdirk.bin: src/kiln/apps/mkdirk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/mkdirk.kiln -lt2
root/bin/rmk.bin: src/kiln/apps/rmk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/rmk.kiln -lt2
root/bin/lsk.bin: src/kiln/apps/lsk.kiln src/kiln/prelude.kiln build/host/kiln build/lib/libt2.a
	@mkdir -p root/bin
	build/host/kiln -o $@ src/kiln/apps/lsk.kiln -lt2
# the shared kiln library (phase 20): src/kiln/lib/*.kiln through kiln -c, one
# member per file, archived into build/lib/libt2.a - a BUILD artifact only,
# nothing lands in root/ (the board's -l dir is /lib, filled when the
# migration ships). Plain make builds it, and all sixteen migrated ports
# (every port but the deferred editk) list it as a build input: a stale or
# missing archive fails their builds loudly. The rebuild trigger is every
# lib source, the compiler, the prelude AND as (kiln -c assembles through
# it internally): a -c member references the prelude's names (put_int) and
# the app face's argv slots (kargc/kargv), so a prelude change recompiles
# the members with it and an as change must rebuild them. The recipe
# removes the archive before ar rc: rc replaces members but never removes
# one, so a retired src/kiln/lib/*.kiln must not survive as a ghost member.
LIBT2_SRC = $(sort $(wildcard src/kiln/lib/*.kiln))
LIBT2_OBJ = $(patsubst src/kiln/lib/%.kiln,build/lib/plain/%.o,$(LIBT2_SRC))
build/lib/libt2.a: $(LIBT2_SRC) src/kiln/prelude.kiln build/host/kiln build/host/ar build/host/as
	@mkdir -p build/lib build/lib/plain
	@for f in $(LIBT2_SRC); do b=$$(basename $$f .kiln); \
	  build/host/kiln -c -o build/lib/plain/$$b.o $$f || exit 1; done
	rm -f $@
	build/host/ar rc $@ $(LIBT2_OBJ)
# the phase-22 members gate (the spec's second probe gate, FIRED on the
# probe's own numbers: members kiln -c -O are 11.23% suite-wide, 1.86% on
# the linked 16-app -O face - docs/NOTES-phase22.md gate 2): a SECOND
# archive whose members are the SAME sources built kiln -c -O. The plain
# archive above stays exactly as today - the plain shipped root/bin ports
# link -lt2 and are byte-frozen by the phase law. Only the -O faces of the
# PC harnesses link -lt2o (kiln's -l machinery maps -lNAME to
# build/lib/libNAME.a): check_ports --pc --opt and bench_kiln.py's ko
# builds. Both archives build their members in their own object dir
# (build/lib/plain, build/lib/objo) so the two recipes can never overwrite
# each other's inputs. The board legs do not stage libt2o.a (PC-only this
# phase); a future board -O leg that links it must stage it into the guest's
# -l dir first.
LIBT2_OBJ_O = $(patsubst src/kiln/lib/%.kiln,build/lib/objo/%.o,$(LIBT2_SRC))
build/lib/libt2o.a: $(LIBT2_SRC) src/kiln/prelude.kiln build/host/kiln build/host/ar build/host/as
	@mkdir -p build/lib build/lib/objo
	@for f in $(LIBT2_SRC); do b=$$(basename $$f .kiln); \
	  build/host/kiln -c -O -o build/lib/objo/$$b.o $$f || exit 1; done
	rm -f $@
	build/host/ar rc $@ $(LIBT2_OBJ_O)
root/lib/t2obj.h: src/lib/t2obj.h
	@mkdir -p root/lib && cp $< root/lib/
root/lib/t2obj.c: src/lib/t2obj.c
	@mkdir -p root/lib && cp $< root/lib/
root/lib/net.c: src/lib/net.c
	@mkdir -p root/lib && cp $< root/lib/
root/lib/mtab.c: src/lib/mtab.c
	@mkdir -p root/lib && cp $< root/lib/
root/lib/sys.h: sys.h
	@mkdir -p root/lib && cp $< root/lib/
root/lib/math.h: src/lib/math.h
	@mkdir -p root/lib && cp $< root/lib/
# Linux/ARM harness: make host && printf 'ls\n' | qemu-arm ./host_linux -r root /bin/sh.bin
host: host_linux.c sys.h src/kernel/netfs.c src/kernel/netfs.h src/kernel/telnetd.c src/kernel/telnetd.h src/kernel/tz.c src/kernel/tz.h
	arm-linux-gnueabihf-gcc -O1 -U_FORTIFY_SOURCE -mthumb -w -o host_linux host_linux.c src/kernel/tz.c -static -lm
# Reference compiler: gcc build of compiler/cc.c as of build/ref/COMMIT (byte-identity reference).
# The git show path is the HISTORIC tree's path (pre src/ move at that commit): do not prefix it.
ref:
	@mkdir -p build/ref
	@test -f build/ref/COMMIT || echo e4fb427 > build/ref/COMMIT
	git show $$(cat build/ref/COMMIT):compiler/cc.c > build/ref/cc.c
	gcc -O2 -w -I . -o build/ref/cc build/ref/cc.c
# the reference compiler for check_ref.py, built once (make ref rebuilds it)
build/ref/cc:
	$(MAKE) ref
check: build/host/nm build/host/ar build/host/objdump build/host/as build/host/ld $(CC_HOST) build/ref/cc
	python3 tests/obj/mkobj.py build/obj/sample.o
	build/host/nm build/obj/sample.o | diff - tests/obj/sample.expected
	@# bad objects: exit status 1 and the exact error message
	@for f in bad-magic bad-trunc bad-name bad-count; do \
	  out=$$(build/host/nm build/obj/$$f.o); st=$$?; \
	  if [ $$st -ne 1 ] || [ "$$out" != "nm: build/obj/$$f.o: not a T2DOS object" ]; then echo "FAIL $$f: status $$st, output '$$out'"; exit 1; fi; \
	done
	@out=$$(build/host/nm build/obj/missing.o); st=$$?; \
	  if [ $$st -ne 1 ] || [ "$$out" != "nm: cannot read build/obj/missing.o" ]; then echo "FAIL missing: status $$st, output '$$out'"; exit 1; fi
	@echo bad-object checks ok
	python3 tools/check_asm.py tests/asm/core.s tests/asm/fpu.s
	python3 tools/check_asm.py --relocs tests/asm/reloc.s | diff - tests/asm/reloc.expected
	test "$$(python3 tools/check_asm.py --inits tests/asm/reloc.s | tr '\n' ' ')" = ".Linit lfun "
	python3 tools/check_asm.py --errors tests/asm/errors/*.s
	@# randomized differential against GNU as (seeded): what as accepts, GNU as assembles to the same bytes
	python3 tools/check_asm.py --diff 3000
	python3 tools/check_link.py --pc
	@# objdump: exact dumps of the sample object and of reloc.s's object, errors, equality with GNU objdump
	build/host/objdump build/obj/sample.o | diff - tests/obj/objdump_sample.expected
	build/host/as -o build/obj/reloc.o tests/asm/reloc.s
	build/host/objdump build/obj/reloc.o | diff - tests/obj/objdump_reloc.expected
	@out=$$(build/host/objdump build/obj/bad-magic.o); st=$$?; \
	  if [ $$st -ne 1 ] || [ "$$out" != "objdump: build/obj/bad-magic.o: not a T2DOS object" ]; then echo "FAIL objdump bad-magic: status $$st, output '$$out'"; exit 1; fi
	@out=$$(build/host/objdump build/obj/missing.o); st=$$?; \
	  if [ $$st -ne 1 ] || [ "$$out" != "objdump: cannot read build/obj/missing.o" ]; then echo "FAIL objdump missing: status $$st, output '$$out'"; exit 1; fi
	@echo objdump error checks ok
	python3 tools/check_asm.py --objdump-corpus
	@# cc (driving as and ld) against the reference compiler (make ref): identical .bin files
	python3 tools/check_ref.py
	@# the cc driver: multi-file programs, assembly and C mixed, archives, pipeline errors
	python3 tools/check_toolchain.py --pc
	@# the tz DST engine: native unit tests of src/kernel/tz.c
	gcc -Wall -o build/host/tz_test tests/tz/test_tz.c && build/host/tz_test
	@# the prelude image: a fresh generation must be byte-identical to the
	@# committed one (a stale image, or a generator that is not deterministic)
	python3 tools/genprelude.py src/kiln/prelude.kiln build/prelude_img.check.c
	@diff build/prelude_img.check.c src/kiln/prelude_img.c || { echo "FAIL prelude_img.c is stale: regenerate with python3 tools/genprelude.py src/kiln/prelude.kiln src/kiln/prelude_img.c"; exit 1; }
	@rm -f build/prelude_img.check.c
	@# editor parity: the C edit.bin must reproduce the blessed keystroke goldens
	@# (and root/bin/editk.bin from Task 5 on, once it exists)
	python3 tools/check_edit.py --pc
.PHONY: ref check
clean:
	rm -rf $(CC_HOST) host_linux root/bin/*.bin build/s
