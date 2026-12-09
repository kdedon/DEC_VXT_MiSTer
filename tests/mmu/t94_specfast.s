; t94_specfast - autoincrement and autodecrement operands of each access
; type and size, the register used again by a later operand of the same
; instruction; absolute (@#) operands at each byte offset, as index base,
; read, write, address and CALLS target; faults on (Rn)+ reads, -(Rn)
; writes, absolute operands and a deferred pointer (the instruction
; restarts once fixed).
;@ dump=18000:20 dump=9000:60 dump=8800:24 dump=8C00:8
	.include "mmsetup.inc"
test:
	movl	#S0+fix_valid, r10
	movl	#S0+^x9000, r7			; results
	movl	#S0+^x8800, r1
	movl	#^x11111111, (r1)
	movl	#^x22222222, 4(r1)
	movl	#^x33333333, 8(r1)
	movl	#^x44444444, 12(r1)
	movl	#^x8899AABB, 16(r1)
; reads
	movl	r1, r2
	movl	(r2)+, r2			; the result replaces R2
	movl	r2, (r7)+
	movl	r1, r2
	addl3	(r2)+, (r2)+, (r7)+
	movl	r2, (r7)+
	movl	r1, r2
	cmpl	(r2)+, r2			; R2 as incremented
	movpsl	(r7)+
	movl	r2, (r7)+
	movl	r1, r2
	movw	(r2)+, r3
	movb	(r2)+, r4
	movl	r3, (r7)+
	movl	r4, (r7)+
	movl	r2, (r7)+
	addl3	#20, r1, r2
	movl	-(r2), r3
	movw	-(r2), r4
	movb	-(r2), r5
	movl	r3, (r7)+
	movl	r4, (r7)+
	movl	r5, (r7)+
	movl	r2, (r7)+
	movl	r1, r2
	movl	#1, r5
	movl	(r2)+[r5], r3			; index with an autoincrement base
	movl	r3, (r7)+
	movl	r2, (r7)+
	addl3	#16, r1, r2
	movl	-(r2)[r5], r3
	movl	r3, (r7)+
	movl	r2, (r7)+
; modify
	movl	r1, r2
	addl2	#1, (r2)+
	incl	(r2)+
	addl3	#16, r1, r3
	decl	-(r3)
	movl	r2, (r7)+
	movl	r3, (r7)+
; writes
	movl	#S0+^x8840, r3
	movl	#^x55, (r3)+
	movw	#^x66, (r3)+
	movb	#^x77, (r3)+
	movl	r3, (r7)+
	movl	#^x99, -(r3)
	movl	r3, (r7)+
	ediv	#3, #10, (r3)+, (r3)+		; two writes through R3
	movl	r3, (r7)+
	ediv	#3, #11, -(r3), (r3)
	movl	r3, (r7)+
	ediv	#3, #14, (r3)+, r3		; the remainder replaces R3
	movl	r3, (r7)+
; addresses
	movl	r1, r2
	moval	(r2)+, r4
	movab	-(r2), r5
	movl	r4, (r7)+
	movl	r5, (r7)+
	movl	r2, (r7)+
	movaw	(r2)+, (r2)+			; a write through R2 after it
	movl	r2, (r7)+
	movl	#S0+^x8860, r6
	movl	#^x04030201, (r6)
	movc3	#4, (r6)+, (r6)+		; source R6, destination R6+1
	movl	r6, (r7)+
	movl	sp, r8
	pushal	(r1)
	pushl	(r8)
	pushl	-(r8)
	movl	r8, (r7)+
	subl3	sp, r8, (r7)+
	movl	(sp)+, (r7)+
	movl	(sp)+, (r7)+
	movl	(sp)+, (r7)+
; absolute, at each offset of a longword
	movl	@#S0+^x8804, (r7)+
	nop
	movl	@#S0+^x8808, (r7)+
	nop
	nop
	movl	@#S0+^x880C, (r7)+
	nop
	nop
	nop
	movl	@#S0+^x8810, (r7)+
	movl	#2, r5
	movl	@#S0+^x8800[r5], (r7)+
	nop
	movl	#^xABCD, @#S0+^x8814
	movab	@#S0+^x8801, (r7)+
	nop
	pushab	@#S0+^x8802[r5]
	movl	(sp)+, (r7)+
	movq	@#S0+^x8804, r2			; quadword and octaword
	movq	r2, @#S0+^x8870
	movo	@#S0+^x8800, r2
	movo	r2, @#S0+^x8878
	movl	r3, (r7)+
	cmpl	@#S0+^x8800, @#S0+^x8804
	movpsl	(r7)+
	calls	#0, @#S0+sub1
	movl	r0, (r7)+
	jmp	@#S0+j1
	halt
j1:	movl	#^x12, (r7)+
; faults: (Rn)+ read, -(Rn) write, absolute read and write
	movl	#S0+^x8C00, r2
	movl	#^x5A5A, (r2)
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	movl	(r2)+, r3
	movl	r2, (r7)+
	movl	r3, (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	addl3	#8, r2, r3
	movl	#^x6B6B, -(r3)
	movl	r3, (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	movl	@#S0+^x8C04, (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	nop
	movl	#^x7C7C, @#S0+^x8C08
	movl	@#S0+^x8C08, (r7)+
	movl	#S0+^x8C00, r4			; displacement deferred
	movl	#S0+^x8C08, 12(r4)
	movl	#^x8D8D, 16(r4)
	bicl2	#PTE_V, @#S0+SPT+<^x46*4>
	mtpr	#S0+^x8C00, #TBIS
	movl	#2, r5
	movl	@12(r4), (r7)+
	movl	@12(r4)[r5], (r7)+
	halt

	.align	4
sub1:	.word	^x0004				; R2
	movl	#^x3C, r2
	movl	#^x4D, r0
	ret
