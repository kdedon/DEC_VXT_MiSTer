; t96_callfuse - CALLS and CALLG whose entry mask read faults (the
; procedure's page invalid; restarted once fixed); then a loop of CALLS,
; CALLG, RET, PUSHR and POPR with register results between them, the bench
; requesting a hardware interrupt (IPL 14, vector 200) every few hundred
; clocks at a point that moves each pair. The interrupt count (R9) is not
; compared, but must be 10 or more; the sums (R6, R7) and the stack are.
;@ dump=18000:20 dump=9000:20 least=R9:A
;@ tbirq=3000:4:200:95:7 board=skip
	.include "mmsetup.inc"
IPL	= ^x12
test:
	movl	#S0+^x9000, r7			; results
	movl	#S0+fix_valid, r10
	bicl2	#PTE_V, @#S0+SPT+<^x2C*4>
	mtpr	#S0+^x5800, #TBIS
	pushl	#3
	calls	#1, @#S0+proc			; the mask read faults
	movl	r0, (r7)+
	bicl2	#PTE_V, @#S0+SPT+<^x2C*4>
	mtpr	#S0+^x5800, #TBIS
	moval	@#S0+alist, r1
	callg	(r1), @#S0+proc
	movl	r0, (r7)+
	movl	sp, (r7)+
; the loop, interrupted
	clrl	r10
	clrl	r9
	moval	@#S0+dev_h, @#^x200
	clrl	r6
	movl	#^x40, r8
	mtpr	#1, #IPL
loop:	pushl	r8
	calls	#1, @#S0+proc
	addl2	r0, r6
	movl	r8, r2
	pushr	#^x0C
	callg	@#S0+alist, @#S0+proc
	popr	#^x0C
	addl3	r0, r2, r7
	addl2	r7, r6
	sobgtr	r8, loop
	mtpr	#^x1F, #IPL
	movl	#S0+^x9010, r7
	movl	r6, (r7)+
	movl	sp, (r7)+
	halt

	.align	2
dev_h:	incl	r9
	rei

alist:	.long	1, 5

	.org	^x5800
proc:	.word	^x0FFC
	movl	4(ap), r2
	movl	r2, r3
	ashl	#1, r3, r4
	addl3	r4, r2, r0
	movl	#^x77, r5
	movl	#^x88, r11
	ret
