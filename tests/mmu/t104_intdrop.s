; t104_intdrop - a device that withdraws its request while the CPU starts the
; interrupt (a receiver read empty or a mask cleared by the instruction the
; interrupt follows). It must still come at the level requested, through the
; device's vector, and not as a software interrupt of the level left over, or
; of level 0 (SCB 80, IPL 0). The bench withdraws each request 4 clocks after
; it came; the loop's instructions take every phase to it. Software level 3
; is pending below the IPL for half of the time, once per pass it is taken.
; (noref: the reference has no such request.)
;@ noref board=skip tbirq=800:5:200:5D:1 tbdrop=4 clocks=2000000
;@ expect=R6:1,R8:0,R9:0,R10:0
SCBB	= ^x11
IPL	= ^x12
SIRR	= ^x14
	.org	^x1000
start:	movl	#^xE000, sp		; interrupt stack (PSL<IS> is set)
	clrl	r0
	movab	unexp, r1
scbfill:
	movl	r1, (r0)+
	cmpl	r0, #^x400
	blss	scbfill
	movab	dev_h, @#^x200
	movab	sw3_h, @#^x8C
	mtpr	#0, #SCBB
	clrl	r6				; an interrupt was taken
	clrl	r8				; at the wrong level
	clrl	r9				; unexpected ones
	clrl	r10				; software interrupts missing
	movl	#^x9000, r5
	movl	#500, r11
loop:	mtpr	#4, #IPL
	mtpr	#3, #SIRR
	movl	r11, (r5)
	addl3	(r5), #7, 4(r5)
	mull3	#3, 4(r5), r2
	nop
	xorl2	r2, (r5)
	ashl	#3, r2, r3
	brb	next
next:	movl	(r5), r3
	incl	r10
	mtpr	#1, #IPL			; level 3 is taken here
	movq	(r5), r2
	addl2	r2, r3
	tstl	r3
	nop
	nop
	movl	r3, 4(r5)
	sobgtr	r11, loop
	mtpr	#31, #IPL
	halt

	.align	4
dev_h:	movl	#1, r6
	movpsl	r0
	extzv	#16, #5, r0, r0
	cmpl	r0, #^x15
	beql	dev_ok
	incl	r8
dev_ok:	rei
	.align	4
sw3_h:	decl	r10
	rei
	.align	4
unexp:	incl	r9
	mtpr	#31, #IPL
	halt
