# SPDX-FileCopyrightText: 2026 Accemic Technologies GmbH
# SPDX-License-Identifier: ISC
# Regenerate the committed Zbs regression inputs from zbs.S.
#
# Only needed when the assembly source changes; the test itself runs from the
# committed zbs-OBJD.txt / zbs-OBJD-noalias.txt / zbs.pcinfo / zbs.pconly with
# just cttd.exe. Requires a RISC-V toolchain with Zbs and Zbkb support
# (binutils >= 2.38).
#
# zbs.pcinfo is the golden for BOTH dumps; after regenerating, check that the
# no-alias dump converts to the same file (run_tests.sh does).
#
# NOTE: zbs.pconly (the dynamic execution trace) is hand-written to match the
# program's control flow and is NOT regenerated here. It was cross-checked
# against a single-step trace of zbs.elf under qemu-riscv32.

TOOLPREFIX ?= riscv32-unknown-elf-
CC      := $(TOOLPREFIX)gcc
OBJDUMP := $(TOOLPREFIX)objdump
Cttd    := ../../../cttd.exe

CFLAGS  := -nostdlib -nostartfiles -march=rv32i_zbs_zbkb -mabi=ilp32 \
           -Wl,-Ttext=0x1000 -Wl,-e,_start

all: zbs-OBJD.txt zbs-OBJD-noalias.txt zbs.pcinfo

zbs.elf: zbs.S
	$(CC) $(CFLAGS) $< -o $@

zbs-OBJD.txt: zbs.elf
	$(OBJDUMP) -d $< > $@

zbs-OBJD-noalias.txt: zbs.elf
	$(OBJDUMP) -d -M no-aliases,numeric $< > $@

zbs.pcinfo: zbs-OBJD.txt
	$(Cttd) -conv -objd $< -pcinfo $@

clean:
	rm -f zbs.elf

.PHONY: all clean
