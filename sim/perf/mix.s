; mix.s - a procedure call loop with the operand specifiers of the X
; server's busiest code: displacement, deferred, absolute, immediate and
; register operands, CALLS and RET. The clocks of the run (CLOCKS) over
; NPASS passes compare CPU changes. Kernel mode, mapping off.
;
;   python3 tools/vasm.py sim/perf/mix.s -o mix.bin    (load at 1000)
;   sim/obj_cpufm/Vtb_cpu mix.bin 1000 1000 10000000

NPASS	= 2000
DAT	= ^x9000

	.org	^x1000
start:	movl	#^x100000, sp
	movl	#DAT, r6
	movl	#DAT+^x40, r2
	movl	#DAT+^x80, r3
	moval	tab, @#DAT
	moval	tab, @#DAT+4
	moval	proc, @#DAT+^x10
	movl	#NPASS, r10
loop:	pushl	r6
	calls	#1, @^x10(r6)
	pushl	r3
	calls	#1, proc2
	sobgtr	r10, loop
	halt

	.align	2
proc:	.word	^x00FC
	movl	4(ap), r6
	movl	8(r2), r4
	addl2	^x10(r2), 8(r2)
	movzwl	2(r6), r5
	ashl	#2, r5, r7
	addl3	^xC(r2), 4(r2), r8
	cmpl	@0(r6), @4(r6)
	bneq	m1
	movl	@#DAT+^x20, r8
	tstb	@#DAT+^x24
	beql	m1
	incl	^x1C(r3)
m1:	movl	#1, @#DAT+^x28
	moval	@#DAT+^x30, r0
	movl	(r0), r1
	movzbl	@8(r2), r0
	cmpl	r4, ^x20(sp)
	bgtr	m2
	movl	r1, ^x30(r3)
m2:	ret

	.align	2
proc2:	.word	^x000C
	movl	4(ap), r3
	movl	8(r3), r2
	clrl	r0
	tstl	r2
	beql	m3
	addl2	#^x12345, r0
	movw	2(r3), r1
	cmpw	r1, #5
	blss	m3
	incl	r0
m3:	movl	r0, 4(r3)
	ret

	.align	4
tab:	.long	1, 2, 3, 4
