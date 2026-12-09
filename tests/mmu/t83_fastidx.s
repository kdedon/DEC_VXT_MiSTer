; t83_fastidx - index mode on every base the CPU's fast operand specifier
; paths decode (register deferred, autoincrement, autodecrement,
; autoincrement deferred, byte/word/long displacement and displacement
; deferred, PC relative, absolute, immediate), for read, modify, write and
; address operands of byte, word, longword and quadword size, and the index
; register equal to the base register. Each case logs the operand (or the
; address) and the base register afterwards. Run on the full system as
; well (tests/mmu/run_full.py): there the prefetch queue is full enough for
; the fast paths, on the CPU bench mostly not.
;@ dump=18000:60
;@ dump=8000:20
	.include "mmsetup.inc"
test:
; the table: longword k at S0+8000+4k holds k * 01010101 + 00102030
	movl	#S0+^x8000, r1
	clrl	r0
fill:	mull3	#^x01010101, r0, r3
	addl3	#^x00102030, r3, (r1)+
	aobleq	#31, r0, fill
; pointers for the deferred modes at S0+8100
	movl	#S0+^x8010, @#S0+^x8100
	movl	#S0+^x8020, @#S0+^x8104
	movl	#3, r2
	movl	#S0+^x8100, r5
	movl	#^x7E7E7E7E, r6

; read operands
	movl	#S0+^x8000, r1
	movl	(r1)[r2], r0
	movl	r0, (r11)+
	movw	(r1)+[r2], r0
	movl	r0, (r11)+
	movl	r1, (r11)+
	movl	#S0+^x8040, r1
	movb	-(r1)[r2], r0
	movl	r0, (r11)+
	movl	r1, (r11)+
	movl	#S0+^x8100, r1
	movl	@(r1)+[r2], r0
	movl	r0, (r11)+
	movl	r1, (r11)+
	movl	#S0+^x8000, r1
	movl	b^4(r1)[r2], r0
	movl	r0, (r11)+
	movzwl	w^8(r1)[r2], r0
	movl	r0, (r11)+
	movzbl	l^12(r1)[r2], r0
	movl	r0, (r11)+
	movl	@b^4(r5)[r2], r0
	movl	r0, (r11)+
	movl	@w^0(r5)[r2], r0
	movl	r0, (r11)+
	movl	tbl[r2], r0
	movl	r0, (r11)+
	movw	w^tbl[r2], r0
	movl	r0, (r11)+
	movl	@#S0+^x8008[r2], r0
	movl	r0, (r11)+
	movq	(r1)[r2], r6
	movl	r6, (r11)+
	movl	r7, (r11)+
	movl	#^x7E7E7E7E, r6
; immediate bases: the address of the immediate data plus the index
	movzbl	#^x7F[r2], r0
	movl	r0, (r11)+
	movzwl	I^#^x1234[r2], r0
	movl	r0, (r11)+
	movl	I^#^x12345678[r2], r0
	movl	r0, (r11)+

; address operands
	moval	(r1)[r2], r0
	movl	r0, (r11)+
	movab	b^4(r1)[r2], r0
	movl	r0, (r11)+
	movaw	tbl[r2], r0
	subl2	#S0+tbl, r0
	movl	r0, (r11)+
	moval	@#S0+^x8008[r2], r0
	movl	r0, (r11)+
	movl	#S0+^x8000, r1
	moval	(r1)+[r2], r0
	movl	r0, (r11)+
	movl	r1, (r11)+

; write and modify operands
	movl	#S0+^x8000, r1
	movl	r6, (r1)[r2]
	movw	r6, b^2(r1)[r2]
	movl	#S0+^x8060, r1
	movb	r6, -(r1)[r2]
	movl	r1, (r11)+
	movl	#S0+^x8000, r1
	addl2	#1, b^8(r1)[r2]
	incw	w^16(r1)[r2]
	movl	r6, tbl+^x20[r2]
	addl2	#2, @#S0+^x8030[r2]
	movl	#S0+^x8100, r1
	incl	@(r1)+[r2]
	movl	r1, (r11)+

; the index register as the base register
	movl	#^x1000, r3
	movl	(r3)[r3], r0
	movl	r0, (r11)+
	movab	b^1(r3)[r3], r0
	movl	r0, (r11)+

	movl	#^x600D, (r11)+
	halt

	.align	4
tbl:	.long	^x11111111, ^x22222222, ^x33333333, ^x44444444
	.long	^x55555555, ^x66666666, ^x77777777, ^x88888888
	.long	^x99999999, ^xAAAAAAAA, ^xBBBBBBBB, ^xCCCCCCCC
	.long	^xDDDDDDDD, ^xEEEEEEEE, ^xF0F0F0F0, ^x0F0F0F0F
