; t125_alignzero - byte and word reads return zero above their size: after a
; read across a longword (which leaves the next longword in the aligner),
; unaligned reads inside one longword, each on a TB miss; aligned ones, whose
; longword holds other bytes; and a word across a longword. The bench fails
; the test if any read returns bits above its size.
;@ dump=8100:8
	.include "mmsetup.inc"
test:
	movl	@#S0+^x8002, r1		; across 8000/8004
	mtpr	#0, #TBIA
	movzwl	@#S0+^x8001, r2		; offset 1
	movl	@#S0+^x8002, r1
	mtpr	#0, #TBIA
	movzwl	@#S0+^x8002, r3		; offset 2
	movl	@#S0+^x8002, r1
	mtpr	#0, #TBIA
	movzbl	@#S0+^x8003, r4		; offset 3
	mtpr	#0, #TBIA
	movzwl	@#S0+^x8000, r5		; aligned word
	mtpr	#0, #TBIA
	movzbl	@#S0+^x8004, r6		; aligned byte
	mtpr	#0, #TBIA
	movzwl	@#S0+^x8003, r7		; word across 8000/8004
	movl	@#S0+^x8002, r1
	mtpr	#0, #TBIA
	locc	#^x33, #2, @#S0+^x8001	; a byte read by the microcode
	movl	r0, r8
	movl	#S0+^x8100, r0
	movl	r2, (r0)+
	movl	r3, (r0)+
	movl	r4, (r0)+
	movl	r5, (r0)+
	movl	r6, (r0)+
	movl	r7, (r0)+
	movl	r8, (r0)+
	movl	r1, (r0)+
	halt

	.org	^x8000
	.long	^x44332211, ^x88776655, ^xCCBBAA99
