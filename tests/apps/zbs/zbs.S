/* SPDX-FileCopyrightText: 2026 Accemic Technologies GmbH */
/* SPDX-License-Identifier: ISC */
/*****************************************************************************
 * Regression program for -conv -objd: bit-manipulation ops are not branches.
 *
 * Every Zbs instruction (bset/bclr/binv/bext, register and immediate form)
 * and Zbkb brev8 starts with 'b' like a conditional branch, but is a linear
 * instruction. They are interleaved with every conditional-branch spelling
 * objdump prints, in both of the dump flavours run_tests.sh converts:
 *   objdump -d                          beq/bne/blt/bge/bltu/bgeu plus the
 *                                       pseudos beqz/bnez/blez/bgez/bltz/bgtz;
 *                                       the Zbs immediate forms lose their 'i'
 *                                       ("bseti t0,t0,13" -> "bset t0,t0,0xd")
 *   objdump -d -M no-aliases,numeric    base mnemonics only, bseti etc. kept
 * Both dumps must convert to the same pcinfo: Zbs/brev8 as L4, branches as
 * BD4 with their target.
 *
 * Control flow: the loop body runs three times (bnez back-edge taken twice),
 * one forward branch (bgeu) is taken, every other branch falls through. A
 * branch to 'fail' must never be taken.
 *
 * .option norvc keeps every instruction 4 bytes. Linked at 0x1000 (see
 * Makefile).
 *****************************************************************************/
	.option norvc
	.section .text
	.globl  _start
_start:
	addi    t0, x0, 0          /* 0x1000  bit field                        */
	addi    t2, x0, 3          /* 0x1004  loop counter = 3                 */
loop:
	bseti   t0, t0, 13         /* 0x1008  Zbs immediate forms              */
	bexti   t1, t0, 13         /* 0x100c  t1 = 1                           */
	beq     t1, x0, fail       /* 0x1010  beqz: not taken                  */
	bclri   t0, t0, 13         /* 0x1014                                   */
	binvi   t0, t0, 4          /* 0x1018                                   */
	bset    t0, t0, t2         /* 0x101c  Zbs register forms               */
	bclr    t0, t0, t2         /* 0x1020                                   */
	binv    t0, t0, t2         /* 0x1024  bit t2 set again                 */
	bext    t1, t0, t2         /* 0x1028  t1 = 1                           */
	beq     t1, x0, fail       /* 0x102c  beqz: not taken                  */
	brev8   t0, t0             /* 0x1030  Zbkb                             */
	addi    t2, t2, -1         /* 0x1034                                   */
	bne     t2, x0, loop       /* 0x1038  bnez: taken twice                */
	addi    a0, x0, 1          /* 0x103c  a0 = 1                           */
	addi    a1, x0, 2          /* 0x1040  a1 = 2                           */
	addi    a2, x0, -1         /* 0x1044  a2 = -1 (0xffffffff unsigned)    */
	beq     a0, a1, fail       /* 0x1048  not taken                        */
	bne     a0, a0, fail       /* 0x104c  not taken                        */
	blt     a1, a0, fail       /* 0x1050  not taken                        */
	bge     a0, a1, fail       /* 0x1054  not taken                        */
	bltu    a2, a0, fail       /* 0x1058  not taken                        */
	bge     x0, a0, fail       /* 0x105c  blez: not taken                  */
	bge     a2, x0, fail       /* 0x1060  bgez: not taken                  */
	blt     a0, x0, fail       /* 0x1064  bltz: not taken                  */
	blt     x0, a2, fail       /* 0x1068  bgtz: not taken                  */
	bgeu    a2, a0, 1f         /* 0x106c  taken, skips the next jump       */
	jal     x0, fail           /* 0x1070                                   */
1:
	jal     x0, done           /* 0x1074                                   */
fail:
	jal     x0, fail           /* 0x1078  self-loop: test program failed   */
done:
	jal     x0, done           /* 0x107c  self-loop = end of trace         */
