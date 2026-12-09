; t70_intlvl_race - a hardware interrupt request that comes while the CPU
; starts a software interrupt. The interrupt microcode must read the
; requested level (savpsw<20:16>) once: with a live level, a software
; request at IPL 4 taken just before the interval clock's request read
; IPL 4 the first time and "hardware" the second (VMS at boot, now and
; then). The SOC has no NICR to start a clock at a chosen time, so the
; bench's request (IPL 15, vector 200) is used: a sync request starts each
; pass, which requests IPL 4 by SIRR at IPL 1F and lowers the IPL after a
; fixed delay; the next request comes one clock later each pass, from 16
; clocks before that MTPR to the software handler's first instruction.
; Both handlers must run once per pass, each at its own IPL. (noref: the reference has no such
; request.)
;@ noref board=skip tbirq=1000:5:200:B5C:1 clocks=1000000
;@ expect=R5:80,R6:80,R7:100,R9:0,R10:15,R11:4
SCBB	= ^x11
IPL	= ^x12
SIRR	= ^x14
NPASS	= 128
COARSE	= 80

	.org	^x1000
start:	movl	#^xE000, sp		; interrupt stack (PSL<IS> is set)
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	scbfill
	movab	dev_h, @#^x200
	movab	sw4_h, @#^x90
	mtpr	#0, #SCBB
	clrl	r5				; the pass
	clrl	r6				; software interrupts taken
	clrl	r7				; hardware interrupts taken
	clrl	r9
	movl	#1, r8				; the next request is a sync
	mtpr	#1, #IPL			; (on the IS: IPL above 0 for REI)
idle:	brb	idle
; the sync's handler returns here
pass:	mtpr	#^x1F, #IPL
	mtpr	#4, #SIRR
	movl	#COARSE, r4
crs:	sobgtr	r4, crs
go:	mtpr	#1, #IPL
	ashl	#1, r5, r0
	addl2	#2, r0
wait:	cmpl	r7, r0				; until the request came
	blss	wait
	incl	r5
	cmpl	r6, r5				; one software interrupt per pass
	beql	next
	movl	#^xBAD, r9
next:	cmpl	r5, #NPASS
	bgeq	done
	movl	#1, r8
	brw	idle
done:	mtpr	#^x1F, #IPL
	clrl	r0
	clrl	r1
	clrl	r2
	clrl	r3
	clrl	r4
	clrl	r8
	halt

	.align	4
sw4_h:	incl	r6
	movpsl	r11				; at IPL 4
	extzv	#16, #5, r11, r11
	cmpl	r11, #4
	beql	sw4_1
	movl	#^xBAD, r9
sw4_1:	rei
	.align	4
dev_h:	incl	r7
	movpsl	r10				; at IPL 15
	extzv	#16, #5, r10, r10
	cmpl	r10, #^x15
	beql	dev_0
	movl	#^xBAD, r9
dev_0:	blbc	r8, dev_1
	clrl	r8				; the sync: start the pass
	movab	pass, (sp)
dev_1:	rei
	.align	4
unexp:	movl	#^xBAD, r9
	halt
